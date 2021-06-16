using System;
using System.Threading.Tasks;

namespace SPTest.Models {
    public class GetUnitTestModel {
        public long RowID { get; set; }
        public int wRowNo { get; set; }
        public long wTestRID { get; set; }
        public long wParamRID { get; set; }
        public string wVersion { get; set; }
        public string wDBName { get; set; }
        public string wConnectionString { get; set; }
        public string wSPName { get; set; }
        public string wParams { get; set; }
        public DateTime? wStartTime { get; set; }
        public DateTime? wEndTime { get; set; }
        public TimeSpan? wSpentTime { get; set; }
        public string wSpentTimeDisplay { get; set; }
        public string wResponse { get; set; }
        public Char? wStatus { get; set; }
        public string wRemark { get; set; }
        public Task task { get; set; }
        public char tbl { get; set; }
    }
}
