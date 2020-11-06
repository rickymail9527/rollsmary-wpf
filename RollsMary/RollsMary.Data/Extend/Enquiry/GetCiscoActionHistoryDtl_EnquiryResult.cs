using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.EnquiryContext {

    public partial class GetCiscoActionHistoryDtl_EnquiryResult {
        private string _wDTMFInput = "";
        private string _wDate = "";
        private string _DurationTime = "";
        private string _StatusCodeDesc = "";

        [DataMember]
        public string wDTMFInput {
            get { return _wDTMFInput ?? ""; }
            set { _wDTMFInput = value; }
        }

        [DataMember]
        public string wDate {
            get { return _wDate ?? ""; }
            set { _wDate = value; }
        }

        [DataMember]
        public string wDurationTime {
            get { return _DurationTime ?? ""; }
            set { _DurationTime = value; }
        }

        [DataMember]
        public string wStatusCodeDesc {
            get { return _StatusCodeDesc ?? ""; }
            set { _StatusCodeDesc = value; }
        }
    }
}