using System;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ForeignDataContext {

    public partial class GetForeignTranDtlInOutResult {

        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }


        private string _NewRecord = "N";

        [DataMember]
        public string NewRecord {
            get { return _NewRecord ?? "N"; }
            set { _NewRecord = value; }
        }
    }
}