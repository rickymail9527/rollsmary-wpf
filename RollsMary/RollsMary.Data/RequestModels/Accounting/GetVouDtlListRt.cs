using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    /// <summary>
    /// 會計->票單查詢List
    /// </summary>
   public class GetVouDtlListRt : BaseListRt {
        [DataMember]
        public string pAccCode { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pEventCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public int pVouId { get; set; }
    }
}
