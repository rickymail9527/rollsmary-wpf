using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class GetExcelExportRt : BaseRt {

        [DataMember]
        public string wReportToken { get; set; }
    }
}