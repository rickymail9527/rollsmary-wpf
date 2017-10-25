using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranLstRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIntroducer { get; set; }

        //Task #37422 別名搜索 20171019
        [DataMember]
        public string pNickName { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public string pStatusOperate { get; set; }

        [DataMember]
        public string pStatusPlace { get; set; }

        [DataMember]
        public DateTime? pFromDateTime { get; set; }

        [DataMember]
        public DateTime? pToDateTime { get; set; }
    }
}
