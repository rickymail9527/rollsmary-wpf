using System.Runtime.Serialization;
// LIMO Sync Expense 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class GetUsrSMS_WebApiRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pCustomerRid { get; set; }
    }
}
