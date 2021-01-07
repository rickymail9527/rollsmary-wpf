using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetShiftUserLstRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public long? pOperateLocationGrp { get; set; }
    }
}
