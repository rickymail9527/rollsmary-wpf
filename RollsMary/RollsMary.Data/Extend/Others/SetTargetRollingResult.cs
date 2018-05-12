using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class SetTargetRollingResult {

        //[DataMember]
        //public bool wIsActivated {
        //    get { return _wStatus.Equals('A'); }
        //    set {
        //        if (value && wStatus != 'A')
        //            wStatus = 'A';
        //        else if (!value && wStatus != 'T')
        //            wStatus = 'T';
        //    }
        //}

        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

    }
}