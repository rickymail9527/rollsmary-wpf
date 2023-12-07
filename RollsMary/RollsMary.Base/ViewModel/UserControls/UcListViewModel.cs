using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcListViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcListViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCLIST;
            ModuleTitle = "Uc List";
        }

        private UcListShowType _ShowType = UcListShowType.ListBox;

        public UcListShowType ShowType {
            get { return _ShowType; }
            set {
                Set(() => ShowType, ref _ShowType, value);
                RaisePropertyChanged("IsShowListBox");
                RaisePropertyChanged("IsShowComboBox");
            }
        }

        public Visibility IsShowListBox { get { return (ShowType == UcListShowType.ListBox || ShowType == UcListShowType.CheckBox) ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility IsShowComboBox { get { return ShowType == UcListShowType.ComboBox ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility IsShowCheckList { get { return ShowType == UcListShowType.CheckList ? Visibility.Visible : Visibility.Collapsed; } }

        public Visibility VisSingleSelect { get { return SelectionMode == System.Windows.Controls.SelectionMode.Single ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisMultiSelect { get { return SelectionMode == System.Windows.Controls.SelectionMode.Multiple && ShowType != UcListShowType.CheckBox ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisCheckBoxSelect { get { return SelectionMode == System.Windows.Controls.SelectionMode.Multiple && ShowType == UcListShowType.CheckBox ? Visibility.Visible : Visibility.Collapsed; } }

        //ExpenseLst
        private Visibility _IsShow = Visibility.Visible;
        public Visibility IsShow {
            get { return _IsShow; }
            set { Set(() => IsShow, ref _IsShow, value); }
        }

        private bool __IsShowText = true;
        public bool IsShowText { get { return __IsShowText; } set { Set(() => IsShowText, ref __IsShowText, value); } }

        public bool __isShowAllOption = false;
        public bool IsShowAllOption {
            get { return __isShowAllOption; }
            set {
                Set(() => IsShowAllOption, ref __isShowAllOption, value);
            }
        }

        private string _ItemListName;
        public string ItemListName {
            get { return _ItemListName; }
            set { Set(() => ItemListName, ref _ItemListName, value); }
        }

        private int _wTextMinWidth = 100;
        public int wTextMinWidth {
            get { return _wTextMinWidth; }
            set { Set(() => wTextMinWidth, ref _wTextMinWidth, value); }
        }

        private List<Option> _ItemList;
        public List<Option> ItemList {
            get { return _ItemList; }
            set {
                Set(() => ItemList, ref _ItemList, value);
                if (value.Count > 0 && ShowType != UcListShowType.CheckBox) { SelectedItem = value.FirstOrDefault(); }
            }
        }

        private Option _SelectedItem;
        public Option SelectedItem {
            get { return _SelectedItem; }
            set {
                Set(() => SelectedItem, ref _SelectedItem, value);
            }
        }

        public string SelectedValue {
            get { return (SelectedItem != null) ? SelectedItem.Key : string.Empty; }
            set {
                SelectedItem = ItemList.Where(q => q.Key == value).FirstOrDefault();
            }
        }

        private System.Windows.Controls.SelectionMode __SelectionMode = System.Windows.Controls.SelectionMode.Single;
        public System.Windows.Controls.SelectionMode SelectionMode {
            get { return __SelectionMode; }
            set {
                Set(() => SelectionMode, ref __SelectionMode, value);
                RaisePropertyChanged("VisSingleSelect");
                RaisePropertyChanged("VisMultiSelect");
                RaisePropertyChanged("VisCheckBoxSelect");

                if (value == System.Windows.Controls.SelectionMode.Multiple) {
                    SelectedItem = null;
                }
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        public string Key { get { return _SelectedItem == null ? "" : _SelectedItem.Key; } }

        public long? KeyID { get { return _SelectedItem == null ? null : _SelectedItem.KeyID; } }

        public string Title { get { return _SelectedItem == null ? "" : _SelectedItem.Title; } }

        public void Reset() {
            if (_isEnabled) {
                if (SelectionMode == System.Windows.Controls.SelectionMode.Multiple) {
                    foreach (var item in ItemList) {
                        item.IsSelected = false;
                    }
                } else {                  
                    SelectedItem = (ItemList != null && ItemList.Count() > 0) ? ItemList[0] : null;             
                }

            }
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = string.Empty;
            //多選
            if (IsShowListBox == Visibility.Visible && (VisMultiSelect == Visibility.Visible || VisCheckBoxSelect == Visibility.Visible) && ShowType != UcListShowType.CheckBox) {
                _desc = string.Empty;
                List<Option> _lst = ItemList.Where(s => s.IsSelected == true).ToList();
                if (_lst != null) {
                    foreach (var item in _lst) {
                        if (!string.IsNullOrEmpty(_desc)) {
                            _desc += ", ";
                        }
                        _desc += string.Format("{0} ", item.Title);
                    }
                }

            } else {
                //正常選一個
                _desc = (SelectedItem != null) ? SelectedItem.Title : string.Empty;
            }
            ////忽略 日期/週期的選擇（@CurrencyRateLstViewModel）
            if (ItemListName == null) {
                return new ShortSearchPanelItemModel();
            }


            return new ShortSearchPanelItemModel() { ItemTitle = ItemListName, ItemValue = _desc };
        }
    }
}