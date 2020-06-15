using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetHotelLst_ReportRt : BaseRt {
        [DataMember]
        public string pLangCd { get; set; }
    }
}