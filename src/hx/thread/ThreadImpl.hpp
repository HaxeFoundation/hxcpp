#ifndef HX_THREAD_THREADIMPL_HPP
#define HX_THREAD_THREADIMPL_HPP

#ifndef HXCPP_H
#include <hxcpp.h>
#endif

#include <hx/thread/Thread.hpp>
#include <hx/thread/CountingSemaphore.hpp>
#include <array>
#include <thread>

HX_DECLARE_CLASS2(hx, thread, ThreadImpl)

namespace hx
{
	namespace thread
	{
		class ThreadImpl_obj final : public Thread_obj
		{
			int cursor;
			Array<uint8_t> scratch;
			Array<Dynamic> slots;
			// The generation of the ThreadLocal each slot value was stored for
			Array<int> slotGenerations;
#if (HXCPP_API_LEVEL < 420)
			Dynamic mDeque;
#endif

		public:
			friend class Scratch;

			struct Native
			{
				std::thread thread;
				std::thread::native_handle_type handle;

				Native();
				Native(Thread_obj::CreateFunction _job, ThreadImpl _thread, CountingSemaphore _semaphore);
			};

			Native* native;
			const int id;

			ThreadImpl_obj(const int _id);
			ThreadImpl_obj(const int _id, Thread_obj::CreateFunction _run, CountingSemaphore _semaphore);

			String getName() HXCPP_OVERRIDE;
			void setName(const String& name) HXCPP_OVERRIDE;

			Dynamic getSlot(const int id, const int generation = 0);
			void setSlot(const int id, const Dynamic& obj, const int generation = 0);

#if (HXCPP_API_LEVEL < 420)
			void send(Dynamic message);
			Dynamic readMessage(bool inBlocked);
#endif

			String toString() HXCPP_OVERRIDE;

			void __Mark(HX_MARK_PARAMS) HXCPP_OVERRIDE;
#ifdef HXCPP_VISIT_ALLOCS
			void __Visit(HX_VISIT_PARAMS) HXCPP_OVERRIDE;
#endif

			static void finalise(hx::Object* obj);
		};
	}
}

#endif
