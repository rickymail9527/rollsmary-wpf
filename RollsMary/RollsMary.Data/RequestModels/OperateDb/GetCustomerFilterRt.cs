using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetCustomerFilterRt : BaseListRt {

        [DataMember]
        public long pCustRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }


        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pStatus { get; set; }


        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public string pNickName { get; set; }


    }
}