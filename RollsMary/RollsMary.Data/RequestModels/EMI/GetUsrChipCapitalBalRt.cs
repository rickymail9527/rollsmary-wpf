using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.EMI {

    [DataContract]
    public class GetUsrChipCapitalBalRt : BaseListRt {

        [DataMember]
        public string pUsrCName { get; set; }
        [DataMember]
        public char pHaveBal { get; set; }
        [DataMember]
        public string pUsrId { get; set; }
        [DataMember]
        public string pBTMCardNo { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }

    }
}