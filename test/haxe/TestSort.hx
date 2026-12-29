import utest.Test;
import utest.Assert;

class SortData
{
   public var value:Int;
   public var id:Int;
   static var ids = 0;

   public function new()
   {
      value = Std.int(Math.random()*500);
      id = ids++;
   }
}

class TestSort extends Test
{
   public function testObjects()
   {
      var tests = new Array<SortData>();
      for(i in 0...100000)
         tests.push( new SortData() );

      var sorted = tests.copy();
      sorted.sort( function(a,b) return a.value - b.value );

      for(i in 1...sorted.length)
      {
         if (sorted[i].value < sorted[i-1].value)
            throw "Index out of order";
         if (sorted[i].value == sorted[i-1].value &&
               sorted[i].id <= sorted[i-1].id )
            throw "Not stable sort";
      }

      var sorted = tests.copy();
      var compares = 0;
      sorted.sort( function(a,b) {
          // Churn some GC
          var array = new Array<Int>();
          compares++;
          array.push(a.value);
          array.push(b.value);
          return array[0] < array[1] ? 1 : array[0] > array[1] ? -1 : 0;
       });

      //Sys.println("\nCompares per log elements:" + (compares/(tests.length*Math.log(tests.length))));

      for(i in 1...sorted.length)
      {
         if (sorted[i].value > sorted[i-1].value)
            throw "Index out of order";
         if (sorted[i].value == sorted[i-1].value &&
               sorted[i].id <= sorted[i-1].id )
            throw "Not stable sort";
      }

      Assert.pass();
   }

   // bool, cpp.UInt8, cpp.Int16 ... are stored by value, like Int, and sort like it
   static function sortsByValue<T>(values:Array<T>, compare:T->T->Int):Bool
   {
      values.sort(compare);
      for(i in 1...values.length)
         if (compare(values[i-1], values[i]) > 0)
            return false;
      return true;
   }

   public function testArithmetic()
   {
      var count = 1000;

      var bools = [for(i in 0...count) (i*7919) % 3 == 0];
      Assert.isTrue( sortsByValue(bools, function(a,b) return (a ? 1 : 0) - (b ? 1 : 0)) );
      Assert.equals( count, bools.length );
      Assert.isFalse( bools[0] );
      Assert.isTrue( bools[count-1] );

      var bytes:Array<cpp.UInt8> = [for(i in 0...count) cast ((i*7919) % 256)];
      Assert.isTrue( sortsByValue(bytes, function(a,b) return (a:Int) - (b:Int)) );

      var shorts:Array<cpp.Int16> = [for(i in 0...count) cast ((i*7919) % 30000 - 15000)];
      Assert.isTrue( sortsByValue(shorts, function(a,b) return (a:Int) - (b:Int)) );

      var singles:Array<cpp.Float32> = [for(i in 0...count) cast (((i*7919) % 1000) / 3)];
      Assert.isTrue( sortsByValue(singles, function(a,b) return a < b ? -1 : a > b ? 1 : 0) );
   }
}

