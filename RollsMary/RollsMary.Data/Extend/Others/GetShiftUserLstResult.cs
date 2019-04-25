using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {
    public partial class GetShiftUserLstResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        private DateTime? _wStartDate;
        [DataMember]
        public DateTime? wStartDate {
            get { return wStartDt; }
            set { _wStartDate = value; }
        }

        private DateTime? _wEndtDate;
        [DataMember]
        public DateTime? wEndDate {
            get { return wEndDt; }
            set { _wEndtDate = value; }
        }

        private DateTime? _wStartTime;
        [DataMember]
        public DateTime? wStartTime {
            get { return wStartDt; }
            set { _wStartTime = value; }
        }

        private DateTime? _wEndtTime;
        [DataMember]
        public DateTime? wEndTime {
            get { return wEndDt; }
            set { _wEndtTime = value; }
        }


    }
}
