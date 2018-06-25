using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

    public partial class GetRptChipCapitalTranByTypeResult {
        private string _tranTypeDesc = "";

        [DataMember]
        public string wTranTypeDesc {
            get {
                _tranTypeDesc = (wTranType == "CS") ? Lang.typeChipTran_CS : Lang.typeChipTran_CR;
                return _tranTypeDesc;
            }
            set {
                _tranTypeDesc = value;
            }
        }
    }
}