using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSAdditionalExpensesBookingRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
