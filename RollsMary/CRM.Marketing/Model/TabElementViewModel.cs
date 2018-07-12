using CRM.Marketing.MarketingService;
using GalaSoft.MvvmLight;
using RollsMary.Share.Global;

namespace CRM.Marketing.Model {
    /// <summary>
    /// Used for tab item header, tab content structure
    /// </summary>
    public class TabElementViewModel : ViewModelBase {
        //Self property
        private GetPreferenceOptionsLstResult __element;
        public GetPreferenceOptionsLstResult Element {
            get { return __element; }
            set { Set(() => Element, ref __element, value); }
        }

        //Self Value
        private string __elementValue;
        public string ElementValue {
            get { return __elementValue; }
            set {
                string _value = value;
                if (_value != "　" && _value.Contains("　"))
                    _value = _value.Replace("　", "");

                Set(() => ElementValue, ref __elementValue, _value);
            }
        }

        //Child elements
        private DataList<TabElementViewModel> __contentLst;
        public DataList<TabElementViewModel> ContentLst {
            get { return __contentLst; }
            set { Set(() => ContentLst, ref __contentLst, value); }
        }
    }
}
