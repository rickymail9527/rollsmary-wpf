using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetShowLstRt : BaseRt {
        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
