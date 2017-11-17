using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

    public partial class GetRptMthEndResult {
        private decimal? _wAllRoll;
        private decimal? _wAllDrink;
        private decimal? _wAllComm;

        [DataMember]
        public decimal? wAllRoll {
            get { return (wC_Roll ?? 0) + (wS_Roll ?? 0) + (wI_Roll ?? 0) + (wCI_Roll ?? 0) + +(wMI_Roll ?? 0); }
            set { _wAllRoll = value; }
        }
        [DataMember]
        public decimal? wAllDrink {
            get { return (wC_Drink ?? 0) + (wS_Drink ?? 0) + (wI_Drink ?? 0) + (wCI_Drink ?? 0) + (wMI_Drink ?? 0); }
            set { _wAllDrink = value; }
        }
        [DataMember]
        public decimal? wAllComm {
            get { return (wC_Comm ?? 0) + (wS_Comm ?? 0) + (wI_Comm ?? 0) + (wCI_Comm ?? 0) + (wMI_Comm ?? 0); }
            set { _wAllComm = value; }
        }

    }
}