using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.PlaceContext {

    public partial class GetFloorPlanResult {
        private string __recordState;

        [DataMember]
        public string RecordState {
            get { return __recordState; }
            set { __recordState = value; }
        }

        private string __wRefRID;

        [DataMember]
        public string wRefRID {
            get { return __wRefRID; }
            set { __wRefRID = value; }
        }
    }
}