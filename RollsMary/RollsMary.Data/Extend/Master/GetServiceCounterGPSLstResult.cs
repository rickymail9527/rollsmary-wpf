using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {

    public partial class GetServiceCounterGPSLstResult {

        [DataMember]
        public bool IsEdit { get; set; }

        public bool IsButtonVisible { get; set; }

        public bool IsSelectedServiceCounter { get; set; }
    }
}