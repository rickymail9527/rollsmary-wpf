using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetCustomerRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pGroup { get; set; }


    }
}