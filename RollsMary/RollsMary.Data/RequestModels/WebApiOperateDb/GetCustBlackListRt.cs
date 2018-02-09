using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {

    [DataContract]
    public class GetCustBlackListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }


        [DataMember]
        public string pCust { get; set; }


    }
}