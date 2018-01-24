using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.TelebetContext {
    public partial class GetCustomerTelbResult {

        [DataMember]
        public string wSysStage_BPlay {
            get {

                return wSysStage;

            }
            set { }
        }

    }
}
