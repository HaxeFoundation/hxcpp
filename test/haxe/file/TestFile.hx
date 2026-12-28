package file;

import utest.Test;
import utest.Assert;

class TestFile extends Test
{
   public function testGetContentEmptyFile()
   {
      Assert.equals('', sys.io.File.getContent('./file/empty.txt'));
   }

   public function testWriteNull()
   {
      var nul = Sys.systemName() == "Windows" ? "NUL" : "/dev/null";

      var out = sys.io.File.write(nul);
      out.writeString("written to the null device\n");
      out.flush();
      out.close();

      Assert.pass();
   }
}
