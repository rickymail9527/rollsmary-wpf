using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetTravelAgencyLstRt : BaseRt {
        [DataMember]
        public string pLangCd { get; set; }
    }
}
