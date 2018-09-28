using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSAdditionalExpensesBookingRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }
        [DataMember]
        public string pGuid { get; set; }

    }

}
