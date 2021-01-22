using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetBaseExcelExportRt : BaseRt {
        [DataMember]
        public string wReportToken { get; set; }
    }
}
