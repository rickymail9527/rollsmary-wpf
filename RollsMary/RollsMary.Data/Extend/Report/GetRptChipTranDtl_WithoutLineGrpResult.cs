using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

    public partial class GetRptChipTranDtl_WithoutLineGrpResult {
        private string _tranTypeDesc = "";

        [DataMember]
        public string wTranTypeDesc {
            get {
                return _tranTypeDesc;
            }
            set {
                _tranTypeDesc = value;
            }
        }
    }
}