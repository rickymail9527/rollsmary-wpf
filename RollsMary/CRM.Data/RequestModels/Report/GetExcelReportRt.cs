using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetExcelReportRt : BaseRt {
        [DataMember]
        public string wReportToken { get; set; }
    }
}
