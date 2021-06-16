using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCustomerWalletInfo_WebApiRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pCustomerRid { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}