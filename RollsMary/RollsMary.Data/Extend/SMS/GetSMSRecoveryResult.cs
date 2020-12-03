using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SMSContext {

    public partial class GetSMSRecoveryResult {
        private string _RecordState;

        [DataMember]
        public string RecordState {
            get {
                return _RecordState;
            }
            set {
                _RecordState = value;
            }
        }

    }
}