using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetForeignTranDtl_RollingResult {
        private bool _wIsSelected;

        [DataMember]
        public bool wIsSelected {
            get {
                return _wIsSelected;
            }
            set { _wIsSelected = value; }
        }
    }
}