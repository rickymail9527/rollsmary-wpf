using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

    public partial class GetRptOperateWinLossCustResult {
        [DataMember]
        public int? wSeqNo { get; set; }
        [DataMember]
        public int? wSectionNo { get; set; }


        [DataMember]
        public string wSettleCurrCode { get; set; }
        [DataMember]
        public string wSettleCurrCName { get; set; }
    }
}