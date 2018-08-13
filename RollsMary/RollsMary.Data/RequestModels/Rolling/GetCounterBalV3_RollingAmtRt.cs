using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetCounterBalV3_RollingAmtRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        /// <summary>
        /// ONly取得yyyy-MM-dd,不帶Time
        /// </summary>
        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pShowType { get; set; }

        [DataMember]
        public string pCounterChipCode { get; set; }

        [DataMember]
        public string pRangeType { get; set; }
    }
}
