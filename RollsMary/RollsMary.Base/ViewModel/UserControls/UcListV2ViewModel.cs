using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcListV2ViewModel : ViewModelBase, IShortItem {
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
                RaisePropertyChanged("IsShowComboCheckBox");

            }
        }

        public Visibility IsShowListBox { get { return (ShowType == UcListShowType.ListBox || ShowType == UcListShowType.CheckBox) ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility IsShowComboBox { get { return ShowType == UcListShowType.ComboBox ? Visibility.Visible : Visibility.Collapsed; } }




        //public Visibility IsShowCheckList { get { return ShowType == UcListShowType.CheckList ? Visibility.Visible : Visibility.Collapsed; } }

        public Visibility VisSingleSelect { get { return SelectionMode == System.Windows.Controls.SelectionMode.Single ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisMultiSelect { get { return SelectionMode == System.Windows.Controls.SelectionMode.Multiple && ShowType != UcListShowType.CheckBox ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisCheckBoxSelect { get { return SelectionMode == System.Windows.Controls.SelectionMode.Multiple && ShowType == UcListShowType.CheckBox ? Visibility.Visible : Visibility.Collapsed; } }

        //ExpenseLst
        private Visibility _IsShow = Visibility.Visible;
        public Visibility IsShow {
            get { return _IsShow; }
            set { Set(() => IsShow, ref _IsShow, value); }
        }

        private Visibility _IsShowCheckList = Visibility.Collapsed;
        public Visibility IsShowCheckList {
            get { return _IsShowCheckList; }
            set { Set(() => IsShowCheckList, ref _IsShowCheckList, value); }
        }



        //private Visibility _IsShowListBox = Visibility.Collapsed;
        //public Visibility IsShowListBox {
        //    get { return _IsShowListBox; }
        //    private set { Set(() => IsShowListBox, ref _IsShowListBox, value); }
        //}

        private bool __IsShowText = true;
        public bool IsShowText { get { return __IsShowText; } set { Set(() => IsShowText, ref __IsShowText, value); } }

        private string _ItemListName;
        public string ItemListName {
            get { return _ItemListName; }
            set { Set(() => ItemListName, ref _ItemListName, value); }
        }

        private string _SelectItemStr;
        public string SelectItemStr {
            get { return _SelectItemStr; }
            set { Set(() => SelectItemStr, ref _SelectItemStr, value); }
        }
        private Visibility _IsShowComboCheckBox = Visibility.Visible;
        public Visibility IsShowComboCheckBox {
            get { return _IsShowComboCheckBox; }
            set { Set(() => IsShowComboCheckBox, ref _IsShowComboCheckBox, value); }
        }

        private Visibility _IsShowSelectedItem = Visibility.Collapsed;
        public Visibility IsShowSelectedItem {
            get { return _IsShowSelectedItem; }
            set { Set(() => IsShowSelectedItem, ref _IsShowSelectedItem, value); }
        }

        private Visibility _IsHiddenSelectedItem = Visibility.Collapsed;
        public Visibility IsHiddenSelectedItem {
            get { return _IsHiddenSelectedItem; }
            set { Set(() => IsHiddenSelectedItem, ref _IsHiddenSelectedItem, value); }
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

        private ICommand _ShowListBoxCommand;
        public ICommand ShowListBoxCommand {
            get { return _ShowListBoxCommand ?? (_ShowListBoxCommand = new RelayCommand(OnShowListBox)); }
        }

        private ICommand _ShowCheckBoxListCommand;
        public ICommand ShowCheckBoxListCommand {
            get { return _ShowCheckBoxListCommand ?? (_ShowCheckBoxListCommand = new RelayCommand(OnShowCheckBoxList)); }
        }

        private ICommand _HiddenCheckBoxListCommand;
        public ICommand HiddenCheckBoxListCommand {
            get { return _HiddenCheckBoxListCommand ?? (_HiddenCheckBoxListCommand = new RelayCommand(OnHiddenCheckBoxList)); }
        }

        private int _wTextMinWidth = 100;
        public int wTextMinWidth {
            get { return _wTextMinWidth; }
            set { Set(() => wTextMinWidth, ref _wTextMinWidth, value); }
        }



        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private void OnShowListBox() {
            IsShowCheckList = IsShowCheckList != Visibility.Visible ? Visibility.Visible : Visibility.Collapsed;
        }

        private void OnShowCheckBoxList() {
            IsShowComboCheckBox = Visibility.Visible;
            IsShowSelectedItem = Visibility.Collapsed;
            IsHiddenSelectedItem = Visibility.Visible;
            IsPopupComboCheckBoxList = true;
        }

        private void OnHiddenCheckBoxList() {
            IsShowComboCheckBox = Visibility.Collapsed;
            IsShowSelectedItem = Visibility.Visible;
            IsHiddenSelectedItem = Visibility.Collapsed;
            IsPopupComboCheckBoxList = false;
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
                    SelectedItem = (ItemList != null) ? ItemList[0] : null;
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



        ////////////////////////////////////
        //public Visibility IsShowComboCheckBox { get { return ShowType == UcListShowType.ComboCheckBox ? Visibility.Visible : Visibility.Collapsed; } }

        private RelayCommand<object> __ComboCheckBoxListkeyCommand;
        public RelayCommand<object> ComboCheckBoxListKeyCommand {
            get {
                if (__ComboCheckBoxListkeyCommand == null) { __ComboCheckBoxListkeyCommand = new RelayCommand<object>((prarm) => ComboCheckBoxListKeyPress(prarm as string)); }
                RaisePropertyChanged("IsPopupComboCheckBoxList");
                return __ComboCheckBoxListkeyCommand;
            }
        }
        private bool __isFocusComboCheckBoxListBtn = false;
        public bool IsFocusComboCheckBoxListBtn {
            get { return __isFocusComboCheckBoxListBtn; }
            set {
                Set(() => IsFocusComboCheckBoxListBtn, ref __isFocusComboCheckBoxListBtn, value);
                RaisePropertyChanged("IsPopupComboCheckBoxList");
            }
        }

        private bool __isFocusComboCheckBoxListLst = false;
        public bool IsFocusComboCheckBoxListLst {
            get { return __isFocusComboCheckBoxListLst; }
            set {
                Set(() => IsFocusComboCheckBoxListLst, ref __isFocusComboCheckBoxListLst, value);
                RaisePropertyChanged("IsPopupComboCheckBoxList");
            }
        }

        //public bool IsPopupComboCheckBoxList { get { return (IsFocusComboCheckBoxListBtn || IsFocusComboCheckBoxListLst); } }

        private bool _IsPopupComboCheckBoxList = false;
        public bool IsPopupComboCheckBoxList {
            get { return _IsPopupComboCheckBoxList; }
            set { Set(() => IsPopupComboCheckBoxList, ref _IsPopupComboCheckBoxList, value); }
        }

        private void ComboCheckBoxListKeyPress(string pKey) {
            if (ItemList != null) {
                switch (pKey) {

                    //case "Btn_GotFocus":

                    //    IsPopupComboCheckBoxList = true;

                    //    break;
                    //case "Btn_LostFocus":
                    //    IsFocusComboCheckBoxListBtn = false;
                    //    IsPopupComboCheckBoxList = false;
                    //    IsShowSelectedItem = Visibility.Visible;
                    //    IsShowComboCheckBox = Visibility.Collapsed;
                    //    SelectItemStr = SetSelectItemStr();
                    //    break;
                    case "Lst_GotFocus":
                        IsFocusComboCheckBoxListLst = true;
                        IsPopupComboCheckBoxList = true;
                        IsShowSelectedItem = Visibility.Collapsed;
                        IsHiddenSelectedItem = Visibility.Visible;
                        break;
                    case "Lst_LostFocus":
                        IsFocusComboCheckBoxListLst = false;
                        IsPopupComboCheckBoxList = false;
                        IsShowComboCheckBox = Visibility.Collapsed;
                        IsShowSelectedItem = Visibility.Visible;
                        IsHiddenSelectedItem = Visibility.Collapsed;
                        SelectItemStr = SetSelectItemStr();
                        break;

                    default:
                        break;
                }
            }
        }

        private string SetSelectItemStr() {
            string str = string.Empty;
            foreach (var item in ItemList.OrderBy(o => o.Key)) {
                if (item.IsSelected) {
                    str = string.IsNullOrEmpty(str) ? ("" + item.Title) : ((str + "\n") + item.Title);
                }

            }
            return str;
        }


    }
}