
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcIntRangeViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcIntRangeViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCINTRANGE;
            ModuleTitle = "Uc IntRange";
        }

        private string _IntRangeText = Lang.txtRange;
        public string IntRangeText { get { return _IntRangeText; } set { Set(() => IntRangeText, ref _IntRangeText, value); } }

        private int? _wFmInt;
        public int? wFmInt { get { return _wFmInt; } set { Set(() => wFmInt, ref _wFmInt, value); } }

        private int? _wToInt;
        public int? wToInt { get { return _wToInt; } set { Set(() => wToInt, ref _wToInt, value); } }

        public void Reset() {
            wFmInt = wToInt = null;
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = string.Empty;
            if (wFmInt != null || wToInt != null) {
                if (wFmInt != null) {
                    _desc = wFmInt.ToString();
                }
                _desc += Lang.global_txtTo;
                if (wToInt != null) {
                    _desc += wToInt.ToString();
                }


            }

            return new ShortSearchPanelItemModel() { ItemTitle = IntRangeText, ItemValue = _desc };
        }
    }
}