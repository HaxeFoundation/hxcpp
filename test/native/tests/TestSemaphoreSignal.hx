package tests;

#if !windows
import sys.thread.Lock;
import sys.thread.Semaphore;
import sys.thread.Thread;
import utest.Assert;
import utest.Test;

/**
	A signal handler that runs on a thread waiting on a semaphore must not change how the wait ends: it is acquired,
	or its timeout expires, at the time it would have without the signal.

	Each case runs with the handler installed with and without SA_RESTART. The system restarts an untimed wait by
	itself only with SA_RESTART, and never restarts a timed one.
**/
@:cppFileCode('
#include <signal.h>
#include <pthread.h>
#include <string.h>

namespace
{
	pthread_t waiter;
	struct sigaction previous;

	void nothing(int) {}

	void install(bool restart)
	{
		struct sigaction action;
		memset(&action, 0, sizeof action);
		action.sa_handler = nothing;
		action.sa_flags = restart ? SA_RESTART : 0;
		sigaction(SIGUSR1, &action, &previous);
	}

	void restore()
	{
		sigaction(SIGUSR1, &previous, nullptr);
	}
}
')
class TestSemaphoreSignal extends Test
{
	public function testTimedWaitStillTimesOut()
	{
		for (restart in [true, false])
		{
			final outcome = interrupt(restart, semaphore -> semaphore.tryAcquire(0.5), [0.2], null);

			Assert.equals("timed out", outcome.result);
			Assert.isTrue(outcome.seconds >= 0.4, 'ended after ${outcome.seconds} s');
		}
	}

	public function testTimedWaitStillAcquires()
	{
		for (restart in [true, false])
		{
			final outcome = interrupt(restart, semaphore -> semaphore.tryAcquire(2), [0.1], 0.3);

			Assert.equals("acquired", outcome.result);
			Assert.isTrue(outcome.seconds >= 0.2 && outcome.seconds < 1.5, 'ended after ${outcome.seconds} s');
		}
	}

	public function testUntimedWaitStillAcquires()
	{
		for (restart in [true, false])
		{
			final outcome = interrupt(restart, semaphore -> { semaphore.acquire(); true; }, [0.1], 0.3);

			Assert.equals("acquired", outcome.result);
			Assert.isTrue(outcome.seconds >= 0.2, 'ended after ${outcome.seconds} s');
		}
	}

	/** Were the timeout counted again from each signal, this wait would end after 1.8 seconds. **/
	public function testTimeoutCountsFromTheCall()
	{
		for (restart in [true, false])
		{
			final outcome = interrupt(restart, semaphore -> semaphore.tryAcquire(1), [0.2, 0.4, 0.6, 0.8], null);

			Assert.equals("timed out", outcome.result);
			Assert.isTrue(outcome.seconds >= 0.9 && outcome.seconds < 1.5, 'ended after ${outcome.seconds} s');
		}
	}

	/**
		Runs `wait` on a thread of its own, signals that thread at each of `signalsAt` (seconds after the wait
		starts), then releases the semaphore at `releaseAt` if one is given. Answers how the wait ended and after
		how long.
	**/
	function interrupt(restart:Bool, wait:Semaphore->Bool, signalsAt:Array<Float>, releaseAt:Null<Float>)
	{
		final semaphore = new Semaphore(0);
		final ready = new Lock();
		final done = new Lock();
		var result = "never ended";
		var seconds = 0.0;

		untyped __cpp__("install({0})", restart);

		Thread.create(() -> {
			untyped __cpp__("waiter = pthread_self()");
			ready.release();

			final started = Sys.time();
			result = try (wait(semaphore) ? "acquired" : "timed out") catch (e:Dynamic) 'threw "$e"';
			seconds = Sys.time() - started;

			done.release();
		});

		ready.wait();

		var elapsed = 0.0;
		for (at in signalsAt)
		{
			Sys.sleep(at - elapsed);
			elapsed = at;
			untyped __cpp__("pthread_kill(waiter, SIGUSR1)");
		}
		if (releaseAt != null)
		{
			Sys.sleep(releaseAt - elapsed);
			semaphore.release();
		}

		done.wait(5);

		untyped __cpp__("restore()");

		return { result: result, seconds: seconds };
	}
}
#end
