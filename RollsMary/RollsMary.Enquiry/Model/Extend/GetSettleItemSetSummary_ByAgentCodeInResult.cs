using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Enquiry.EnquiryService {
    public partial class GetSettleItemSetSummary_ByAgentCodeInResult {

        private Visibility __ShowVisibility = Visibility.Collapsed;
        public Visibility ShowVisibility {
            get {
                return __ShowVisibility;
            }
            set {
                __ShowVisibility = value;
                RaisePropertyChanged("ShowVisibility");
            }
        }
        private bool __IsShowOpen = false;
        public bool IsShowOpen {
            get { return __IsShowOpen; }
            set {
                __IsShowOpen = value;
                RaisePropertyChanged("IsShowOpen");

            }
        }

        private ObservableCollection<GetSettleItemSetSummary_ByAgentCodeInResult> _SettleCommDtlLst;
        public ObservableCollection<GetSettleItemSetSummary_ByAgentCodeInResult> SettleCommDtlLst {
            get {
                return _SettleCommDtlLst;
            }
            set {
                _SettleCommDtlLst = value;
                RaisePropertyChanged("SettleCommDtlLst");

            }
        }

        public string ChipCodeDisplay {
            get {
                return Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.FirstOrDefault(x => x.Key == this.wChipCode) == null ? string.Empty : Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.FirstOrDefault(x => x.Key == this.wChipCode).Title;
            }
        }

        public string PlaceDisplay {
            get {
                return Share.Global.OptionLst.PlayTypeCodeLst.Options.FirstOrDefault(x => x.Key == this.wPlayType) == null ? this.wCompCName : string.Format("{0}({1})", new object[] { this.wCompCName, Share.Global.OptionLst.PlayTypeCodeLst.Options.FirstOrDefault(x => x.Key == this.wPlayType).Title });
            }
        }
    }
}
