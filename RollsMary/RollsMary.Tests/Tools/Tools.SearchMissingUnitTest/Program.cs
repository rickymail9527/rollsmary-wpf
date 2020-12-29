using System;

namespace MissingUnitTestCases {
    class Program {
        static void Main(string[] args) {
            GetMissingTestCase getMissingCase = new GetMissingTestCase();
            Console.WriteLine("Getting Data,please wait...");
            getMissingCase.GetMissingUnitTestList();
            //getMissingCase.ExportToExcel();
            Console.WriteLine("The data has been exported to  Excel/DB.Press Any Key To Exit...");
            Console.ReadKey();
        }
    }
}
