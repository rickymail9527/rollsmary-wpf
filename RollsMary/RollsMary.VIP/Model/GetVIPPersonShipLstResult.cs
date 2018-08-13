using RollsMary.Share.Models;
using RollsMary.VIP.Provider;

namespace RollsMary.VIP.VIPService {
    public partial class GetVIPPersonShipLstResult {
        public GetVIPPersonShipLstResult() {
            this.PropertyChanged += (sender, e) => this.wHasChanged = true;
        }

        public bool wIsEdit { get; set; }

        public bool wHasChanged { get; set; }

        private OptionProvider __personProvider;
        public OptionProvider PersonProvider {
            get { return __personProvider; }
            set {
                __personProvider = value;
                this.RaisePropertyChanged(nameof(PersonProvider));
            }
        }

        private Option __selectedPerson;
        public Option SelectedPerson {
            get { return __selectedPerson; }
            set {
                __selectedPerson = value;
                this.RaisePropertyChanged(nameof(SelectedPerson));

                this.wVIPPersonRefRid = value?.KeyID ?? 0;
            }
        }
    }
}
