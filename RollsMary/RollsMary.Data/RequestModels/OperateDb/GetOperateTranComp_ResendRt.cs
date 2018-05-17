using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranComp_ResendRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int pSeqNo { get; set; }


        [DataMember]
        public int pSectionNo { get; set; }
    }
}
