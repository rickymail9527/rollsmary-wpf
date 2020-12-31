using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CreditControlContext {

    public partial class GetCreditControlAgentContactHistoryV2Result {
        private string _wLabel_Display;

        [DataMember]
        public string wLabel_Display {
            get { return _wLabel_Display; }
            set { _wLabel_Display = value; }
        }
    }
}