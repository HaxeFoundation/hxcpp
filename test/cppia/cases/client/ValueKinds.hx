package cases.client;

/**
	An expression gives the same value whether the surrounding code asks for it as an Int, a Float, a String or a Dynamic.
**/
class ValueKinds extends Test {
	static function asString(v:String) {
		return v;
	}

	static function asFloat(v:Float) {
		return v;
	}

	static function asDynamic(v:Dynamic):Dynamic {
		return v;
	}

	function testCharCode() {
		final s = "School";
		Assert.equals("c83", "c" + s.charCodeAt(0));
		Assert.equals("c83", "c" + StringTools.fastCodeAt(s, 0));
		Assert.equals("cS", "c" + s.charAt(0));
		Assert.equals(41.5, s.charCodeAt(0) * 0.5);
		Assert.equals(83.0, asFloat(s.charCodeAt(0)));
		Assert.equals(83.0, asFloat(StringTools.fastCodeAt(s, 0)));
	}

	function testArrayIndexAsFloat() {
		final a = [4, 7, 9, 7];
		Assert.equals(0.5, a.indexOf(7) * 0.5);
		Assert.equals(1.5, a.lastIndexOf(7) * 0.5);
	}

	function testArrayBool() {
		final typed = [4, 7, 9], any:Array<Dynamic> = [4, 7, 9];
		Assert.equals("true", asString("" + typed.contains(7)));
		Assert.equals("false", asString("" + any.contains(8)));
		Assert.isTrue(Std.isOfType(asDynamic(typed.contains(7)), Bool));
		Assert.isTrue(Std.isOfType(asDynamic(any.contains(7)), Bool));
		Assert.isTrue(Std.isOfType(asDynamic(typed.remove(7)), Bool));
		Assert.isTrue(Std.isOfType(asDynamic(any.remove(7)), Bool));
	}

	function testLocalFunctionBool() {
		final limit = Common.count;
		final over = function(v:Int):Bool return v > limit;
		Assert.equals("true", asString("" + over(limit + 1)));
		Assert.isTrue(Std.isOfType(asDynamic(over(limit - 1)), Bool));
	}

	function testIntArithmeticAsFloat() {
		// outside the largest Int the result wraps first, and is a Float after
		var big = 2147483647, low = -2147483647 - 1, one = 1;
		Assert.equals(2147483645.0, asFloat(big * 3));
		Assert.equals(2147483647.0, asFloat(low - one));
	}
}
