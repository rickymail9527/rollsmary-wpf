using RollsMary.Share.Models;
using System.Collections.ObjectModel;

namespace RollsMary.VIP.VIPService {
    public partial class GetVIPPersonShipLstResult {
        public GetVIPPersonShipLstResult() {
            this.PropertyChanged += (sender, e) => this.wHasChanged = true;
        }

        public bool wIsEdit { get; set; }

        public bool wHasChanged { get; set; }

        public ObservableCollection<Option> __personLst;
        public ObservableCollection<Option> PersonLst {
            get { return __personLst ?? (__personLst = new ObservableCollection<Option>()); }
        }
    }
}
