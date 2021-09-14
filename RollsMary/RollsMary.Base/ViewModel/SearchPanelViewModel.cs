using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Provider;
using RollsMary.Base.Service;
using RollsMary.Base.SystemClass;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel {

    public class SearchPanelViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcCompanyVM != null) {
                _UcCompanyVM.Cleanup();
            }
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Cleanup();
            }

            if (_UcStaffVM != null) {
                _UcStaffVM.Cleanup();
            }

            if (_UcDateVM != null) {
                _UcDateVM.Cleanup();
            }
            if (_UcDate2VM != null) {
                _UcDate2VM.Cleanup();
            }
            if (_UcDate3VM != null) {
                _UcDate3VM.Cleanup();
            }
            if (_UcDate4VM != null) {
                _UcDate4VM.Cleanup();
            }
            if (_UcDateTimePeriodVM != null) {
                _UcDateTimePeriodVM.Cleanup();
            }
            if (_UcDateTimePeriod2VM != null) {
                _UcDateTimePeriod2VM.Cleanup();
            }
            if (_UcDateTimePeriod3VM != null) {
                _UcDateTimePeriod3VM.Cleanup();
            }
            if (_UcDateTimePeriod4VM != null) {
                _UcDateTimePeriod4VM.Cleanup();
            }
            if (_UcRoleVM != null) {
                _UcRoleVM.Cleanup();
            }

            if (_UcList1VM != null) {
                _UcList1VM.Cleanup();
            }
            if (_UcList2VM != null) {
                _UcList2VM.Cleanup();
            }
            if (_UcList3VM != null) {
                _UcList3VM.Cleanup();
            }
            if (_UcList4VM != null) {
                _UcList4VM.Cleanup();
            }
            if (_UcList5VM != null) {
                _UcList5VM.Cleanup();
            }
            if (_UcList6VM != null) {
                _UcList6VM.Cleanup();
            }
            if (_UcList7VM != null) {
                _UcList7VM.Cleanup();
            }
            if (_UcList8VM != null) {
                _UcList8VM.Cleanup();
            }
            if (_UcList9VM != null) {
                _UcList9VM.Cleanup();
            }
            if (_UcList10VM != null) {
                _UcList10VM.Cleanup();
            }
            if (_UcList11VM != null) {
                _UcList11VM.Cleanup();
            }
            if (_UcList12VM != null) {
                _UcList12VM.Cleanup();
            }
            if (_UcList13VM != null) {
                _UcList13VM.Cleanup();
            }
            if (_UcList14VM != null) {
                _UcList14VM.Cleanup();
            }
            if (_UcList15VM != null) {
                _UcList15VM.Cleanup();
            }
            if (_UcList16VM != null) {
                _UcList16VM.Cleanup();
            }
            if (_UcList17VM != null) {
                _UcList17VM.Cleanup();
            }
            if (_UcList18VM != null) {
                _UcList18VM.Cleanup();
            }
            if (_UcList19VM != null) {
                _UcList19VM.Cleanup();
            }
            if (_UcList20VM != null) {
                _UcList20VM.Cleanup();
            }

            if (_UcIntRangeVM != null) {
                _UcIntRangeVM.Cleanup();
            }
            if (_UcIntRangeVM2 != null) {
                _UcIntRangeVM2.Cleanup();
            }
            if (_UcIntRangeVM3 != null) {
                _UcIntRangeVM3.Cleanup();
            }
            if (_UcIntRangeVM4 != null) {
                _UcIntRangeVM4.Cleanup();
            }
            if (_UcIntRangeVM5 != null) {
                _UcIntRangeVM5.Cleanup();
            }
            if (_UcIntRangeVM6 != null) {
                _UcIntRangeVM6.Cleanup();
            }
            if (_UcIntRangeVM7 != null) {
                _UcIntRangeVM7.Cleanup();
            }
            if (_UcIntRangeVM8 != null) {
                _UcIntRangeVM8.Cleanup();
            }
            if (_UcIntRangeVM9 != null) {
                _UcIntRangeVM9.Cleanup();
            }
            if (_UcIntRangeVM10 != null) {
                _UcIntRangeVM10.Cleanup();
            }
            if (_UcIntRangeVM11 != null) {
                _UcIntRangeVM11.Cleanup();
            }

            if (_UcIntRangeVM12 != null) {
                _UcIntRangeVM12.Cleanup();
            }

            if (_UcIntRangeVM13 != null) {
                _UcIntRangeVM13.Cleanup();
            }

            if (_UcDateShiftVM != null) {
                _UcDateShiftVM.Cleanup();
            }

            if (UcCustomerVM != null) {
                UcCustomerVM.Cleanup();
            }


            if (_UcCustomerIDVM != null) {
                _UcCustomerIDVM.Cleanup();
            }

            if (_UcDepartmentVM != null) {
                _UcDepartmentVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SearchPanelViewModel>(TypeKey);
        }

        private IBaseRepository __repository = new BaseRepository();
        private string __ParentFunctionCd;
        private bool __GenSearchStr = false;
        public SearchPanelViewModel() { }
        public SearchPanelViewModel(string pParentFunctionCd) {
            __ParentFunctionCd = pParentFunctionCd;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "SEARCHPANEL";
            ModuleTitle = "Search Panel";
        }

        public string ConfigFuncfionCd = "";

        private bool _IsFilterEnabled = true;
        public bool IsFilterEnabled {
            get { return _IsFilterEnabled; }
            set { Set(() => IsFilterEnabled, ref _IsFilterEnabled, value); }
        }

        private Visibility _VisFilterBtn = Visibility.Collapsed;
        public Visibility VisFilterBtn {
            get { return _VisFilterBtn; }
            set { Set(() => VisFilterBtn, ref _VisFilterBtn, value); }
        }

        private Visibility _VisAdv = Visibility.Collapsed;
        public Visibility VisAdv {
            get { return _VisAdv; }
            set { Set(() => VisAdv, ref _VisAdv, value); }
        }
        public Visibility VisAdvBtn {
            get {
                if (SearchPanelModel.Where(q => q.pParentPanel == ParentPanel.AdvPanel).Any()) {
                    return Visibility.Visible;
                } else {
                    return Visibility.Collapsed;
                }
            }
        }

        private Visibility _VisSearchPanel = Visibility.Visible;

        public Visibility VisSearchPanel {
            get { return _VisSearchPanel; }
            set {
                Set(() => VisSearchPanel, ref _VisSearchPanel, value);
                VisShortSearchPanel = (VisSearchPanel == Visibility.Visible) ? Visibility.Collapsed : Visibility.Visible;
            }
        }

        private Visibility _VisShortSearchPanel = Visibility.Collapsed;

        public Visibility VisShortSearchPanel {
            get { return _VisShortSearchPanel; }
            set { Set(() => VisShortSearchPanel, ref _VisShortSearchPanel, value); }
        }

        private int _wTextMinWidth = 100;

        public int wTextMinWidth {
            get { return _wTextMinWidth; }
            set { Set(() => wTextMinWidth, ref _wTextMinWidth, value); }
        }



        private ObservableCollection<ShortSearchPanelItemModel> __ShortSearchPanelItemList_ForStr;

        public ObservableCollection<ShortSearchPanelItemModel> ShortSearchPanelItemList_ForStr {
            get { return __ShortSearchPanelItemList_ForStr; }
            set { Set(() => ShortSearchPanelItemList_ForStr, ref __ShortSearchPanelItemList_ForStr, value); }
        }


        private ObservableCollection<ShortSearchPanelItemModel> __ShortSearchPanelItemList;

        public ObservableCollection<ShortSearchPanelItemModel> ShortSearchPanelItemList {
            get { return __ShortSearchPanelItemList; }
            set { Set(() => ShortSearchPanelItemList, ref __ShortSearchPanelItemList, value); }
        }


        private bool __CanConfig = false;
        public bool CanConfig {
            get { return __CanConfig; }
            set {
                Set(() => CanConfig, ref __CanConfig, value);
                if (value) {
                    Load_Data();
                }
            }
        }

        private ICommand _VisAdvCommand;
        public ICommand VisAdvCommand {
            get {
                if (_VisAdvCommand == null) {
                    _VisAdvCommand = new RelayCommand(() => Set_VisAdv());
                }
                return _VisAdvCommand;
            }
        }

        private ICommand __ConfigCommand;
        public ICommand ConfigCommand {
            get {
                if (__ConfigCommand == null) {
                    __ConfigCommand = new RelayCommand(() => Pop_Config());
                }

                return __ConfigCommand;
            }
        }

        private ICommand _VisSearchPanelCommand;
        public ICommand VisSearchPanelCommand {
            get {
                if (_VisSearchPanelCommand == null) {
                    _VisSearchPanelCommand = new RelayCommand(() => Set_VisSearchPanel());
                }
                return _VisSearchPanelCommand;
            }
        }

        private ICommand _ReOptionCommand;
        public ICommand ReOptionCommand {
            get {
                if (_ReOptionCommand == null) {
                    _ReOptionCommand = new RelayCommand(() => OnReOptionCommand());
                }
                return _ReOptionCommand;
            }
        }


        public List<SearchPanelModel> SearchPanelModel;

        private ObservableCollection<GetFunctionFilterResult> __FunctionFilterData;
        public ObservableCollection<GetFunctionFilterResult> FunctionFilterData { get { return __FunctionFilterData; } set { Set(() => FunctionFilterData, ref __FunctionFilterData, value); } }

        private string __ConfigStr;

        public string ConfigStr {
            get { return __ConfigStr; }
            set {
                Set(() => ConfigStr, ref __ConfigStr, value);
                Set_Config(value ?? "");
            }
        }

        private double __ShortPanelMaxWidth;

        public double ShortPanelMaxWidth {
            get { return __ShortPanelMaxWidth; }
            set { Set(() => ShortPanelMaxWidth, ref __ShortPanelMaxWidth, value); }
        }

        #region Custom View
        private bool __itemListConfig = false;
        public bool ItemListConfig {
            get { return __itemListConfig; }
            set {
                Set(() => ItemListConfig, ref __itemListConfig, value);
            }
        }

        private DataList<Option> __itemList;
        public DataList<Option> ItemList {
            get { return __itemList; }
            set {
                Set(() => ItemList, ref __itemList, value);
                if (__itemList != null) {
                    if (__itemList.Where(obj => obj.IsSelected).Count() > 0)
                        __itemList.Where(obj => obj.IsSelected).ToList().ForEach(obj => SelectedItem = obj);
                }
            }
        }

        private Option __selectedItem;
        public Option SelectedItem {
            get { return __selectedItem; }
            set {
                Set(() => SelectedItem, ref __selectedItem, value);
                //Used to trigger property changed, don't remove.
                if (SelectedItem != null)
                    SelectedItem.IsSelected = SelectedItem.IsSelected;
                RaisePropertyChanged("SelectedItem_Display");
                RaisePropertyChanged("IsSelectedItem_Display");
            }
        }

        public string SelectedItem_Display {
            get {
                return (SelectedItem == null || SelectedItem.Key == "") ? "" : "(" + SelectedItem.Title + ")";
            }
        }

        public bool IsSelectedItem_Display {
            get { return ItemListConfig && (SelectedItem != null); }
        }
        #endregion		

        #region Function
        public void RefreshLayout() {
            RaisePropertyChanged("NViswLocation");
            RaisePropertyChanged("NViswDate");
            RaisePropertyChanged("NViswDate2");
            RaisePropertyChanged("NViswDate3");
            RaisePropertyChanged("NViswDate4");
            RaisePropertyChanged("NViswDateTimePeriod");
            RaisePropertyChanged("NViswDateTimePeriod2");
            RaisePropertyChanged("NVisUcDateShift");
            RaisePropertyChanged("NViswCompany");
            RaisePropertyChanged("NViswCompany2");
            RaisePropertyChanged("NViswAgentCode");
            RaisePropertyChanged("NViswAgentCode2");
            RaisePropertyChanged("NViswUsrId");
            RaisePropertyChanged("NVisAgentList");
            RaisePropertyChanged("NViswRole");
            RaisePropertyChanged("NViswCurrCode");
            RaisePropertyChanged("NVisUcList1");
            RaisePropertyChanged("NVisUcList2");
            RaisePropertyChanged("NVisUcList3");
            RaisePropertyChanged("NVisUcList4");
            RaisePropertyChanged("NVisUcList5");
            RaisePropertyChanged("NVisUcList6");
            RaisePropertyChanged("NVisUcList7");
            RaisePropertyChanged("NVisUcList8");
            RaisePropertyChanged("NVisUcList9");
            RaisePropertyChanged("NVisUcList10");
            RaisePropertyChanged("NVisUcList11");
            RaisePropertyChanged("NVisUcList12");
            RaisePropertyChanged("NVisUcList13");
            RaisePropertyChanged("NVisUcList14");
            RaisePropertyChanged("NVisUcList15");
            RaisePropertyChanged("NVisUcList16");
            RaisePropertyChanged("NVisUcList17");
            RaisePropertyChanged("NVisUcList18");
            RaisePropertyChanged("NVisUcList19");
            RaisePropertyChanged("NVisUcList20");
            RaisePropertyChanged("NViswText1");
            RaisePropertyChanged("NViswText2");
            RaisePropertyChanged("NViswText3");
            RaisePropertyChanged("NViswText4");
            RaisePropertyChanged("NViswText5");
            RaisePropertyChanged("NViswText7");
            RaisePropertyChanged("NViswCheckBox1");
            RaisePropertyChanged("NViswCheckBox2");
            RaisePropertyChanged("NViswCheckBox3");
            RaisePropertyChanged("NViswCheckBox4");
            RaisePropertyChanged("NViswCheckBox5");
            RaisePropertyChanged("NViswCheckBox6");
            RaisePropertyChanged("NViswCheckBox7");
            RaisePropertyChanged("NViswCheckBox8");
            RaisePropertyChanged("NViswCheckBox9");
            RaisePropertyChanged("NViswCheckBox10");
            RaisePropertyChanged("NViswCheckBox11");
            RaisePropertyChanged("NViswCheckBox12");
            RaisePropertyChanged("NViswCheckBox13");
            RaisePropertyChanged("NViswCheckBox14");
            RaisePropertyChanged("NViswCheckBox15");
            RaisePropertyChanged("NViswCheckBox16");
            RaisePropertyChanged("NViswCheckBox17");
            RaisePropertyChanged("NViswCheckBox18");
            RaisePropertyChanged("NViswCheckBox19");
            RaisePropertyChanged("NViswCheckBox20");
            RaisePropertyChanged("NViswCheckBox21");
            RaisePropertyChanged("NViswCheckBox22");
            RaisePropertyChanged("NViswCheckBox23");
            RaisePropertyChanged("NViswCheckBox24");
            RaisePropertyChanged("NViswCheckBox25");
            RaisePropertyChanged("NVisUcIntRange");
            RaisePropertyChanged("NVisUcIntRange2");
            RaisePropertyChanged("NVisUcIntRange3");
            RaisePropertyChanged("NVisUcIntRange4");
            RaisePropertyChanged("NVisUcIntRange5");
            RaisePropertyChanged("NVisUcIntRange6");
            RaisePropertyChanged("NVisUcIntRange7");
            RaisePropertyChanged("NVisUcIntRange8");
            RaisePropertyChanged("NVisUcIntRange9");
            RaisePropertyChanged("NVisUcIntRange10");
            RaisePropertyChanged("NVisUcIntRange11");
            RaisePropertyChanged("NVisUcIntRange12");
            RaisePropertyChanged("NVisUcIntRange13");
            RaisePropertyChanged("NVisCustomerID");
            RaisePropertyChanged("NViswAutoCompleteTB1");
            RaisePropertyChanged("NViswAutoCompleteTB2");
            RaisePropertyChanged("NViswAutoCompleteTB3");

            //AViswCheckBox1
            RaisePropertyChanged("AViswCheckBox1");

            RaisePropertyChanged("SeqwLocation");
            RaisePropertyChanged("SeqwDate");
            RaisePropertyChanged("SeqwDate2");
            RaisePropertyChanged("SeqwDate3");
            RaisePropertyChanged("SeqwDate4");
            RaisePropertyChanged("SeqwDateTimePeriod");
            RaisePropertyChanged("SeqwDateTimePeriod2");
            RaisePropertyChanged("SeqUcDateShift");
            RaisePropertyChanged("SeqwCompany");
            RaisePropertyChanged("SeqwCompany2");
            RaisePropertyChanged("SeqwAgentCode");
            RaisePropertyChanged("SeqwAgentCode2");
            RaisePropertyChanged("SeqwUsrId");
            RaisePropertyChanged("SeqAgentList");
            RaisePropertyChanged("SeqwRole");
            RaisePropertyChanged("SeqwCurrCode");
            RaisePropertyChanged("SeqUcList1");
            RaisePropertyChanged("SeqUcList2");
            RaisePropertyChanged("SeqUcList3");
            RaisePropertyChanged("SeqUcList4");
            RaisePropertyChanged("SeqUcList5");
            RaisePropertyChanged("SeqUcList6");
            RaisePropertyChanged("SeqUcList7");
            RaisePropertyChanged("SeqUcList8");
            RaisePropertyChanged("SeqUcList9");
            RaisePropertyChanged("SeqUcList10");
            RaisePropertyChanged("SeqUcList11");
            RaisePropertyChanged("SeqUcList12");
            RaisePropertyChanged("SeqUcList13");
            RaisePropertyChanged("SeqUcList14");
            RaisePropertyChanged("SeqUcList15");
            RaisePropertyChanged("SeqUcList16");
            RaisePropertyChanged("SeqUcList17");
            RaisePropertyChanged("SeqUcList18");
            RaisePropertyChanged("SeqUcList19");
            RaisePropertyChanged("SeqUcList20");
            RaisePropertyChanged("SeqwText1");
            RaisePropertyChanged("SeqwText2");
            RaisePropertyChanged("SeqwText3");
            RaisePropertyChanged("SeqwText4");
            RaisePropertyChanged("SeqwText5");
            RaisePropertyChanged("SeqwText7");
            RaisePropertyChanged("SeqwCheckBox1");
            RaisePropertyChanged("SeqwCheckBox2");
            RaisePropertyChanged("SeqwCheckBox3");
            RaisePropertyChanged("SeqwCheckBox4");
            RaisePropertyChanged("SeqwCheckBox5");
            RaisePropertyChanged("SeqwCheckBox6");
            RaisePropertyChanged("SeqwCheckBox7");
            RaisePropertyChanged("SeqwCheckBox8");
            RaisePropertyChanged("SeqwCheckBox9");
            RaisePropertyChanged("SeqwCheckBox10");
            RaisePropertyChanged("SeqwCheckBox11");
            RaisePropertyChanged("SeqwCheckBox12");
            RaisePropertyChanged("SeqwCheckBox13");
            RaisePropertyChanged("SeqwCheckBox14");
            RaisePropertyChanged("SeqwCheckBox15");
            RaisePropertyChanged("SeqwCheckBox16");
            RaisePropertyChanged("SeqwCheckBox17");
            RaisePropertyChanged("SeqwCheckBox18");
            RaisePropertyChanged("SeqwCheckBox19");
            RaisePropertyChanged("SeqwCheckBox20");
            RaisePropertyChanged("SeqwCheckBox21");
            RaisePropertyChanged("SeqwCheckBox22");
            RaisePropertyChanged("SeqwCheckBox23");
            RaisePropertyChanged("SeqwCheckBox24");
            RaisePropertyChanged("SeqwCheckBox25");
            RaisePropertyChanged("SeqUcIntRange");
            RaisePropertyChanged("SeqUcIntRange2");
            RaisePropertyChanged("SeqUcIntRange3");
            RaisePropertyChanged("SeqUcIntRange4");
            RaisePropertyChanged("SeqUcIntRange5");
            RaisePropertyChanged("SeqUcIntRange6");
            RaisePropertyChanged("SeqUcIntRange7");
            RaisePropertyChanged("SeqUcIntRange8");
            RaisePropertyChanged("SeqUcIntRange9");
            RaisePropertyChanged("SeqUcIntRange10");
            RaisePropertyChanged("SeqUcIntRange11");
            RaisePropertyChanged("SeqUcIntRange12");
            RaisePropertyChanged("SeqUcIntRange13");
            RaisePropertyChanged("SeqUcCustomerID");
            RaisePropertyChanged("SeqUcDepartment");
            RaisePropertyChanged("SeqUcPhotoUpload");
            RaisePropertyChanged("SeqwAutoCompleteTB1");
            RaisePropertyChanged("SeqwAutoCompleteTB2");
            RaisePropertyChanged("SeqwAutoCompleteTB3");
        }

        private void Set_VisAdv() {
            VisAdv = VisAdv == Visibility.Collapsed ? Visibility.Visible : Visibility.Collapsed;
        }

        private void Set_VisSearchPanel(Visibility? pSearchPanel = null) {
            if (pSearchPanel == null) {
                VisSearchPanel = (VisSearchPanel == Visibility.Collapsed) ? Visibility.Visible : Visibility.Collapsed;
            } else {
                VisSearchPanel = (Visibility)pSearchPanel;
            }

            SetShortSearchPanel();
        }


        private void Pop_Config() {

            CreatePopup(typeof(View.SearchPanelConfigView), "", new Base.Model.SearchPanelConfigModel() { bFunctionCd = ConfigFuncfionCd, pSearchPanelViewModel = this }, true);
        }

        private int Get_Seq(SearchControl pControl) {
            if (SearchPanelModel != null) {
                if (SearchPanelModel.Where(q => q.pControl == pControl).Any()) {
                    return SearchPanelModel.Where(q => q.pControl == pControl).Select(s => s.pSeq).FirstOrDefault();
                } else {
                    return 0;
                }
            } else {
                return 0;
            }
        }

        private Visibility Get_Vis(SearchControl pControl, ParentPanel pPanel) {
            if (SearchPanelModel != null) {
                if (SearchPanelModel.Where(q => q.pControl == pControl).Any()) {
                    SearchPanelModel _spm = SearchPanelModel.Where(q => q.pControl == pControl).FirstOrDefault();
                    return (_spm.pVisibility && _spm.pParentPanel == pPanel) ? Visibility.Visible : Visibility.Collapsed;
                } else {
                    return Visibility.Collapsed;
                }
            } else {
                return Visibility.Collapsed;
            }
        }

        private SearchPanelModel Get_Record(SearchControl pControl) {
            if (SearchPanelModel != null) {
                if (SearchPanelModel.Where(q => q.pControl == pControl).Any()) {
                    return SearchPanelModel.Where(q => q.pControl == pControl).FirstOrDefault();
                } else {
                    return new SearchPanelModel();
                }
            } else {
                return new SearchPanelModel();
            }
        }

        private bool Get_Enable(SearchControl pControl) {
            if (SearchPanelModel != null) {
                if (SearchPanelModel.Where(q => q.pControl == pControl).Any()) {
                    return SearchPanelModel.Where(q => q.pControl == pControl).Select(s => s.pIsEnable).FirstOrDefault();
                } else {
                    return true;
                }
            } else {
                return true;
            }
        }

        //For Config
        public void Set_Config(string pFilter) {
            Reset();
            foreach (var item in pFilter.Split('#').ToList()) {
                List<string> _Lst = item.Split('%').ToList();

                try {
                    string _CtlName = _Lst[0];
                    SearchControl _Ctl;
                    Enum.TryParse<SearchControl>(_CtlName, out _Ctl);
                    if (!string.IsNullOrEmpty(_CtlName)) {


                        foreach (var SubItem in _Lst[1].Split('&').ToList()) {
                            try {

                                List<string> _ValueLst = SubItem.Split('=').ToList();
                                string _Name = _ValueLst[0];
                                string _Value = _ValueLst[1];

                                switch (_Ctl) {
                                    case SearchControl.AgentCode:
                                        if (_Name == "wAgentCodeIn") {
                                            UcAgentCodeVM.wAgentCodeIn = _Value;
                                        }
                                        break;
                                    case SearchControl.AgentCode2:
                                        if (_Name == "wAgentCodeIn") {
                                            UcAgentCodeVM2.wAgentCodeIn = _Value;
                                        }
                                        break;
                                    case SearchControl.UsrId:
                                        break;
                                    case SearchControl.AgentListCode:
                                        break;
                                    case SearchControl.Role:
                                        break;
                                    case SearchControl.CurrCode:
                                        break;
                                    case SearchControl.Location:
                                        break;
                                    case SearchControl.Company:
                                        break;
                                    case SearchControl.Company2:
                                        break;
                                    case SearchControl.Date:
                                        Set_UcDate_Config(_Name, _Value, UcDateVM);
                                        break;
                                    case SearchControl.Date2:
                                        Set_UcDate_Config(_Name, _Value, UcDate2VM);
                                        break;
                                    case SearchControl.Date3:
                                        Set_UcDate_Config(_Name, _Value, UcDate3VM);
                                        break;
                                    case SearchControl.Date4:
                                        Set_UcDate_Config(_Name, _Value, UcDate4VM);
                                        break;
                                    case SearchControl.DateTimePeriod:
                                        Set_UcDateTimePeriod_Config(_Name, _Value, UcDateTimePeriodVM);
                                        break;
                                    case SearchControl.DateTimePeriod2:
                                        Set_UcDateTimePeriod_Config(_Name, _Value, UcDateTimePeriod2VM);
                                        break;
                                    case SearchControl.DateTimePeriod3:
                                        Set_UcDateTimePeriod_Config(_Name, _Value, UcDateTimePeriod3VM);
                                        break;
                                    case SearchControl.DateTimePeriod4:
                                        Set_UcDateTimePeriod_Config(_Name, _Value, UcDateTimePeriod4VM);
                                        break;
                                    case SearchControl.DateShift:
                                        break;
                                    case SearchControl.UcList1:
                                        Set_UcList_Config(_Name, _Value, UcList1VM);
                                        break;
                                    case SearchControl.UcList2:
                                        Set_UcList_Config(_Name, _Value, UcList2VM);
                                        break;
                                    case SearchControl.UcList3:
                                        Set_UcList_Config(_Name, _Value, UcList3VM);
                                        break;
                                    case SearchControl.UcList4:
                                        Set_UcList_Config(_Name, _Value, UcList4VM);
                                        break;
                                    case SearchControl.UcList5:
                                        Set_UcList_Config(_Name, _Value, UcList5VM);
                                        break;
                                    case SearchControl.UcList6:
                                        Set_UcList_Config(_Name, _Value, UcList6VM);
                                        break;
                                    case SearchControl.UcList7:
                                        Set_UcList_Config(_Name, _Value, UcList7VM);
                                        break;
                                    case SearchControl.UcList8:
                                        Set_UcList_Config(_Name, _Value, UcList8VM);
                                        break;
                                    case SearchControl.UcList9:
                                        Set_UcList_Config(_Name, _Value, UcList9VM);
                                        break;
                                    case SearchControl.UcList10:
                                        Set_UcList_Config(_Name, _Value, UcList10VM);
                                        break;
                                    case SearchControl.UcList11:
                                        Set_UcList_Config(_Name, _Value, UcList11VM);
                                        break;
                                    case SearchControl.UcList12:
                                        Set_UcList_Config(_Name, _Value, UcList12VM);
                                        break;
                                    case SearchControl.UcList13:
                                        Set_UcList_Config(_Name, _Value, UcList13VM);
                                        break;
                                    case SearchControl.UcList14:
                                        Set_UcList_Config(_Name, _Value, UcList14VM);
                                        break;
                                    case SearchControl.UcList15:
                                        Set_UcList_Config(_Name, _Value, UcList15VM);
                                        break;
                                    case SearchControl.UcList16:
                                        Set_UcList_Config(_Name, _Value, UcList16VM);
                                        break;
                                    case SearchControl.UcList17:
                                        Set_UcList_Config(_Name, _Value, UcList17VM);
                                        break;
                                    case SearchControl.UcList18:
                                        Set_UcList_Config(_Name, _Value, UcList18VM);
                                        break;
                                    case SearchControl.UcList19:
                                        Set_UcList_Config(_Name, _Value, UcList19VM);
                                        break;
                                    case SearchControl.UcList20:
                                        Set_UcList_Config(_Name, _Value, UcList20VM);
                                        break;
                                    case SearchControl.Text1:
                                        if (_Name == "wText") {
                                            wText1 = _Value;
                                        }
                                        break;
                                    case SearchControl.Text2:
                                        if (_Name == "wText") {
                                            wText2 = _Value;
                                        }
                                        break;
                                    case SearchControl.Text3:
                                        if (_Name == "wText") {
                                            wText3 = _Value;
                                        }
                                        break;
                                    case SearchControl.Text4:
                                        if (_Name == "wText") {
                                            wText4 = _Value;
                                        }
                                        break;
                                    case SearchControl.Text5:
                                        if (_Name == "wText") {
                                            wText5 = _Value;
                                        }
                                        break;
                                    case SearchControl.Text7:
                                        if (_Name == "wText") {
                                            wText7 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox1:
                                        if (_Name == "CheckValue") {
                                            wCheckBox1 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox2:
                                        if (_Name == "CheckValue") {
                                            wCheckBox2 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox3:
                                        if (_Name == "CheckValue") {
                                            wCheckBox3 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox4:
                                        if (_Name == "CheckValue") {
                                            wCheckBox4 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox5:
                                        if (_Name == "CheckValue") {
                                            wCheckBox5 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox6:
                                        if (_Name == "CheckValue") {
                                            wCheckBox6 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox7:
                                        if (_Name == "CheckValue") {
                                            wCheckBox7 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox8:
                                        if (_Name == "CheckValue") {
                                            wCheckBox8 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox9:
                                        if (_Name == "CheckValue") {
                                            wCheckBox9 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox10:
                                        if (_Name == "CheckValue") {
                                            wCheckBox10 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox11:
                                        if (_Name == "CheckValue") {
                                            wCheckBox11 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox12:
                                        if (_Name == "CheckValue") {
                                            wCheckBox12 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox13:
                                        if (_Name == "CheckValue") {
                                            wCheckBox13 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox14:
                                        if (_Name == "CheckValue") {
                                            wCheckBox14 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox15:
                                        if (_Name == "CheckValue") {
                                            wCheckBox15 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox16:
                                        if (_Name == "CheckValue") {
                                            wCheckBox16 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox17:
                                        if (_Name == "CheckValue") {
                                            wCheckBox17 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox18:
                                        if (_Name == "CheckValue") {
                                            wCheckBox18 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox19:
                                        if (_Name == "CheckValue") {
                                            wCheckBox19 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox20:
                                        if (_Name == "CheckValue") {
                                            wCheckBox20 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox21:
                                        if (_Name == "CheckValue") {
                                            wCheckBox21 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox22:
                                        if (_Name == "CheckValue") {
                                            wCheckBox22 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox23:
                                        if (_Name == "CheckValue") {
                                            wCheckBox23 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox24:
                                        if (_Name == "CheckValue") {
                                            wCheckBox24 = _Value;
                                        }
                                        break;
                                    case SearchControl.CheckBox25:
                                        if (_Name == "CheckValue") {
                                            wCheckBox25 = _Value;
                                        }
                                        break;
                                    case SearchControl.UcIntRange:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM);
                                        break;
                                    case SearchControl.UcIntRange2:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM2);
                                        break;
                                    case SearchControl.UcIntRange3:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM3);
                                        break;
                                    case SearchControl.UcIntRange4:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM4);
                                        break;
                                    case SearchControl.UcIntRange5:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM5);
                                        break;
                                    case SearchControl.UcIntRange6:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM6);
                                        break;
                                    case SearchControl.UcIntRange7:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM7);
                                        break;
                                    case SearchControl.UcIntRange8:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM8);
                                        break;
                                    case SearchControl.UcIntRange9:
                                        Set_UcIntRange_Config(_Name, _Value, UcIntRangeVM9);
                                        break;
                                    case SearchControl.UcCustomer:
                                        break;
                                    case SearchControl.UcCustomerID:
                                        break;
                                    case SearchControl.UcDepartment:
                                        break;
                                    case SearchControl.UcPhotoUpload:
                                        break;
                                }
                            } catch (System.Exception) {

                            }

                        }
                    }

                } catch (System.Exception) {

                }

            }
        }

        private void Set_UcList_Config(string pName, string pValue, UserControls.UcListViewModel pUcListVM) {
            if (pName == "SelectedItem") {
                if (pUcListVM.SelectionMode == SelectionMode.Single) {
                    foreach (var SelectedItem in pUcListVM.ItemList.Where(q => q.Key == pValue)) {
                        pUcListVM.SelectedItem = SelectedItem;
                    }
                } else {
                    foreach (var ListItem in pValue.Split(',')) {
                        foreach (var SelectedItem in pUcListVM.ItemList.Where(q => q.Key == ListItem)) {
                            SelectedItem.IsSelected = true;
                        }
                    }
                }
            }
        }

        private void Set_UcIntRange_Config(string _Name, string _Value, UserControls.UcIntRangeViewModel pUcIntRangeVM) {
            if (_Name == "wFmInt") {
                pUcIntRangeVM.wFmInt = int.Parse(_Value);
            }
            if (_Name == "wToInt") {
                pUcIntRangeVM.wToInt = int.Parse(_Value);
            }
        }

        private void Set_UcDateTimePeriod_Config(string _Name, string _Value, UserControls.UcDateTimePeriodViewModel pUcDateTimePeriodVM) {
            //if (_Name == "wDateShift") {
            //    pUcDateTimePeriodVM.wDateShift = _Value;
            //}

            if (!string.IsNullOrEmpty(_Value)) {
                double _tmpDoubleVal;
                DateTime _tmpDateTimeVal;
                if (_Name == "wFmDate" && double.TryParse(_Value, out _tmpDoubleVal)) {
                    pUcDateTimePeriodVM.wFmDate = DateTime.UtcNow.AddHours(8).AddDays(_tmpDoubleVal);
                } else if (_Name == "wFmDate" && DateTime.TryParse(_Value, out _tmpDateTimeVal)) {
                    pUcDateTimePeriodVM.wFmDate = _tmpDateTimeVal.Date;
                }
                if (_Name == "wToDate" && double.TryParse(_Value, out _tmpDoubleVal)) {
                    pUcDateTimePeriodVM.wToDate = DateTime.UtcNow.AddHours(8).AddDays(_tmpDoubleVal);
                } else if (_Name == "wToDate" && DateTime.TryParse(_Value, out _tmpDateTimeVal)) {
                    pUcDateTimePeriodVM.wToDate = _tmpDateTimeVal.Date;
                }
            }

            //if (_Name == "wFmTime") {
            //    pUcDateTimePeriodVM.wFmTime = DateTime.Parse(_Value);
            //}
            //if (_Name == "wToTime") {
            //    pUcDateTimePeriodVM.wToTime = DateTime.Parse(_Value);
            //}
        }

        private void Set_UcDate_Config(string pName, string pValue, UserControls.UcDateViewModel pUcDateVM) {
            double _tmpDoubleVal;
            DateTime _tmpDateTimeVal;
            if (pName == "wDate" && !string.IsNullOrEmpty(pValue)) {
                if (double.TryParse(pValue, out _tmpDoubleVal))
                    pUcDateVM.wDate = DateTime.UtcNow.AddHours(8).AddDays(_tmpDoubleVal);
                else if (DateTime.TryParse(pValue, out _tmpDateTimeVal))
                    pUcDateVM.wDate = _tmpDateTimeVal.Date;
            }
        }

        // Get
        public string Get_Config() {
            string _ConfigStr = "";

            foreach (var item in SearchPanelModel) {
                _ConfigStr += item.pControl.ToString() + "%";

                switch (item.pControl) {
                    case SearchControl.AgentCode:
                        _ConfigStr += "wAgentCodeIn" + UcAgentCodeVM.wAgentCodeIn;
                        break;
                    case SearchControl.AgentCode2:
                        _ConfigStr += "wAgentCodeIn" + UcAgentCodeVM2.wAgentCodeIn;
                        break;
                    case SearchControl.UsrId:
                        break;
                    case SearchControl.AgentListCode:
                        break;
                    case SearchControl.Role:
                        break;
                    case SearchControl.CurrCode:
                        break;
                    case SearchControl.Location:
                        break;
                    case SearchControl.Company:
                        break;
                    case SearchControl.Company2:
                        break;
                    case SearchControl.Date:
                        _ConfigStr += Get_UcDate_Config(item, UcDateVM);
                        break;
                    case SearchControl.Date2:
                        _ConfigStr += Get_UcDate_Config(item, UcDate2VM);
                        break;
                    case SearchControl.Date3:
                        _ConfigStr += Get_UcDate_Config(item, UcDate3VM);
                        break;
                    case SearchControl.Date4:
                        _ConfigStr += Get_UcDate_Config(item, UcDate4VM);
                        break;
                    case SearchControl.DateTimePeriod:
                        _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriodVM);
                        break;
                    case SearchControl.DateTimePeriod2:
                        _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriod2VM);
                        break;
                    case SearchControl.DateTimePeriod3:
                        _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriod3VM);
                        break;
                    case SearchControl.DateTimePeriod4:
                        _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriod4VM);
                        break;
                    case SearchControl.DateShift:
                        break;
                    case SearchControl.UcList1:
                        _ConfigStr += Get_UcList_Config(item, UcList1VM);
                        break;
                    case SearchControl.UcList2:
                        _ConfigStr += Get_UcList_Config(item, UcList2VM);
                        break;
                    case SearchControl.UcList3:
                        _ConfigStr += Get_UcList_Config(item, UcList3VM);
                        break;
                    case SearchControl.UcList4:
                        _ConfigStr += Get_UcList_Config(item, UcList4VM);
                        break;
                    case SearchControl.UcList5:
                        _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList6:
                        _ConfigStr += Get_UcList_Config(item, UcList6VM);
                        break;
                    case SearchControl.UcList7:
                        _ConfigStr += Get_UcList_Config(item, UcList7VM);
                        break;
                    case SearchControl.UcList8:
                        _ConfigStr += Get_UcList_Config(item, UcList8VM);
                        break;
                    case SearchControl.UcList9:
                        _ConfigStr += Get_UcList_Config(item, UcList9VM);
                        break;
                    case SearchControl.UcList10:
                        _ConfigStr += Get_UcList_Config(item, UcList10VM);
                        break;
                    case SearchControl.UcList11:
                        _ConfigStr += Get_UcList_Config(item, UcList11VM);
                        break;
                    case SearchControl.UcList12:
                        _ConfigStr += Get_UcList_Config(item, UcList12VM);
                        break;
                    case SearchControl.UcList13:
                        _ConfigStr += Get_UcList_Config(item, UcList13VM);
                        break;
                    case SearchControl.UcList14:
                        _ConfigStr += Get_UcList_Config(item, UcList14VM);
                        break;
                    case SearchControl.UcList15:
                        _ConfigStr += Get_UcList_Config(item, UcList15VM);
                        break;
                    case SearchControl.UcList16:
                        _ConfigStr += Get_UcList_Config(item, UcList16VM);
                        break;
                    case SearchControl.UcList17:
                        _ConfigStr += Get_UcList_Config(item, UcList17VM);
                        break;
                    case SearchControl.UcList18:
                        _ConfigStr += Get_UcList_Config(item, UcList18VM);
                        break;
                    case SearchControl.UcList19:
                        _ConfigStr += Get_UcList_Config(item, UcList19VM);
                        break;
                    case SearchControl.UcList20:
                        _ConfigStr += Get_UcList_Config(item, UcList20VM);
                        break;
                    case SearchControl.Text1:
                        _ConfigStr += "wText" + "=" + wText1;
                        break;
                    case SearchControl.Text2:
                        _ConfigStr += "wText" + "=" + wText2;
                        break;
                    case SearchControl.Text3:
                        _ConfigStr += "wText" + "=" + wText3;
                        break;
                    case SearchControl.Text4:
                        _ConfigStr += "wText" + "=" + wText4;
                        break;
                    case SearchControl.Text5:
                        _ConfigStr += "wText" + "=" + wText5;
                        break;
                    case SearchControl.Text7:
                        _ConfigStr += "wText" + "=" + wText7;
                        break;
                    case SearchControl.CheckBox1:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox1;
                        break;
                    case SearchControl.CheckBox2:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox2;
                        break;
                    case SearchControl.CheckBox3:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox3;
                        break;
                    case SearchControl.CheckBox4:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox4;
                        break;
                    case SearchControl.CheckBox5:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox5;
                        break;
                    case SearchControl.CheckBox6:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox6;
                        break;
                    case SearchControl.CheckBox7:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox7;
                        break;
                    case SearchControl.CheckBox8:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox8;
                        break;
                    case SearchControl.CheckBox9:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox9;
                        break;
                    case SearchControl.CheckBox10:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox10;
                        break;
                    case SearchControl.CheckBox11:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox11;
                        break;
                    case SearchControl.CheckBox12:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox12;
                        break;
                    case SearchControl.CheckBox13:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox13;
                        break;
                    case SearchControl.CheckBox14:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox14;
                        break;
                    case SearchControl.CheckBox15:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox15;
                        break;
                    case SearchControl.CheckBox16:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox16;
                        break;
                    case SearchControl.CheckBox17:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox17;
                        break;
                    case SearchControl.CheckBox18:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox18;
                        break;
                    case SearchControl.CheckBox19:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox19;
                        break;
                    case SearchControl.CheckBox20:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox20;
                        break;
                    case SearchControl.CheckBox21:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox21;
                        break;
                    case SearchControl.CheckBox22:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox22;
                        break;
                    case SearchControl.CheckBox23:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox23;
                        break;
                    case SearchControl.CheckBox24:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox24;
                        break;
                    case SearchControl.CheckBox25:
                        _ConfigStr += "CheckValue" + "=" + wCheckBox25;
                        break;
                    case SearchControl.UcIntRange:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM);
                        break;
                    case SearchControl.UcIntRange2:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM2);
                        break;
                    case SearchControl.UcIntRange3:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM3);
                        break;
                    case SearchControl.UcIntRange4:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM4);
                        break;
                    case SearchControl.UcIntRange5:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM5);
                        break;
                    case SearchControl.UcIntRange6:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM6);
                        break;
                    case SearchControl.UcIntRange7:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM7);
                        break;
                    case SearchControl.UcIntRange8:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM8);
                        break;
                    case SearchControl.UcIntRange9:
                        _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM9);
                        break;
                    case SearchControl.UcCustomer:
                        break;
                    case SearchControl.UcCustomerID:
                        break;
                    case SearchControl.UcDepartment:
                        break;
                    case SearchControl.UcPhotoUpload:
                        break;
                    default:
                        break;
                }
                _ConfigStr += "#";
            }

            return _ConfigStr;
        }

        private string Get_UcList_Config(Model.SearchPanelModel pitem, UserControls.UcListViewModel pUcListVM) {
            string _RtnStr = "SelectedItem" + "=";
            if (pitem.pUcList_SelectionMode == SelectionMode.Single) {
                _RtnStr += pUcListVM.SelectedItem.Key;
            } else {
                foreach (var SelectedItem in pUcListVM.ItemList.Where(q => q.IsSelected == true)) {
                    _RtnStr += SelectedItem.Key + ",";
                }
            }
            return _RtnStr;
        }

        private string Get_UcIntRange_Config(Model.SearchPanelModel pitem, UserControls.UcIntRangeViewModel pUcIntRangeVM) {
            string _RtnStr = "wFmInt" + "=" + pUcIntRangeVM.wFmInt;
            _RtnStr += "&" + "wToInt" + "=" + pUcIntRangeVM.wToInt;
            return _RtnStr;
        }

        private string Get_UcDateTimePeriod_Config(Model.SearchPanelModel pitem, UserControls.UcDateTimePeriodViewModel pUcDateTimePeriodVM) {
            //string _RtnStr = "wDateShift" + "=" + pUcDateTimePeriodVM.wDateShift;
            string _RtnStr = "wFmDate" + "=" + (pUcDateTimePeriodVM.wFmDate == null ? "" : ((DateTime)pUcDateTimePeriodVM.wFmDate - DateTime.UtcNow.AddHours(8)).TotalDays.ToString());
            _RtnStr += "&" + "wToDate" + "=" + (pUcDateTimePeriodVM.wToDate == null ? "" : ((DateTime)pUcDateTimePeriodVM.wToDate - DateTime.UtcNow.AddHours(8)).TotalDays.ToString());
            //_RtnStr += "&" + "wFmTime" + "=" + pUcDateTimePeriodVM.wFmTime;
            //_RtnStr += "&" + "wToTime" + "=" + pUcDateTimePeriodVM.wToTime;
            return _RtnStr;
        }

        private string Get_UcDate_Config(Model.SearchPanelModel pitem, UserControls.UcDateViewModel pUcDateVM) {
            string _RtnStr = "wDate" + "=" + (pUcDateVM.wDate == null ? "" : ((DateTime)pUcDateVM.wDate - DateTime.UtcNow.AddHours(8)).TotalDays.ToString());
            return _RtnStr;
        }

        private async void Load_Data() {

            GetFunctionFilterRp _u = await __repository.GetFunctionFilter(new GetFunctionFilterRt() {
                pFunctionCd = ConfigFuncfionCd,
                pDept = LoginInfo.wDept ?? string.Empty,
                pLineGrp = LoginInfo.wLineGrp ?? string.Empty,
                pStatus = 'A'
            });

            if (_u.wRecordCount > 0) {
                FunctionFilterData = new ObservableCollection<GetFunctionFilterResult>();
                FunctionFilterData.Add(new GetFunctionFilterResult() { wName = "", wFilter = "" });
                foreach (var item in _u.wLst) {
                    FunctionFilterData.Add(item);
                }
            }

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            switch (pFunctionCd) {
                case ViewModelCode.SEARCHPANELCONFIG:
                    Load_Data();
                    break;
            }
        }

        private string GetFormatSearchPanelTextValue(string pName, string pValue) {
            return string.Format("{0}:{1}, ", pName, pValue);

        }

        #endregion Function

        //------------------------------------------------------------------------

        private void AddShortItem(IShortItem pShortItemVm) {
            ShortSearchPanelItemModel _item = pShortItemVm.ToShortItem();
            if (!string.IsNullOrEmpty(_item.ItemValue)) {
                AddShortItem(_item);
            }
        }
        private void AddShortItem(IShortItemList pShortItemVm) {
            List<ShortSearchPanelItemModel> _itemList = pShortItemVm.ToShortItem();
            if (_itemList != null) {
                foreach (var _item in _itemList) {
                    if (!string.IsNullOrEmpty(_item.ItemValue) && !string.IsNullOrWhiteSpace(_item.ItemValue)) {
                        AddShortItem(_item);
                    }
                }
            }
        }
        private void AddShortItem(string pTitle, string pValue) {
            if (!string.IsNullOrEmpty(pValue)) {
                AddShortItem(new ShortSearchPanelItemModel() { ItemTitle = pTitle, ItemValue = pValue });
            }
        }
        private void AddShortItem(string pTitle, string pValue, string pValue2) {
            if (!string.IsNullOrEmpty(pValue) || !string.IsNullOrEmpty(pValue2)) {
                pValue = string.IsNullOrEmpty(pValue) ? string.Empty : pValue;
                pValue += string.IsNullOrEmpty(pValue2) ? string.Empty : string.Format(" {0}", pValue2);
                AddShortItem(new ShortSearchPanelItemModel() { ItemTitle = pTitle, ItemValue = pValue });
            }
        }
        private void AddShortItem(string pTitle, string pValue, List<Option> pOptionList) {
            string _desc = pOptionList.Where(s => s.Key == pValue).Select(s => s.Title).FirstOrDefault();
            if (!string.IsNullOrEmpty(_desc)) {
                AddShortItem(new ShortSearchPanelItemModel() { ItemTitle = pTitle, ItemValue = _desc });
            }
        }

        private void AddShortItem(ShortSearchPanelItemModel pItem) {
            if (__GenSearchStr) {
                ShortSearchPanelItemList_ForStr.Add(pItem);
            } else {
                ShortSearchPanelItemList.Add(pItem);
                /* if (ShortSearchPanelItemList != null && ShortSearchPanelItemList.Count() < 9) {
                     ShortSearchPanelItemList.Add(pItem);
                 } else if (ShortSearchPanelItemList2.Count() < 9) {
                     ShortSearchPanelItemList2.Add(pItem);
                 } else {
                     ShortSearchPanelItemList3.Add(pItem);
                 }
                 */
            }
        }
        private void SetShortSearchPanel() {
            if (!__GenSearchStr) {
                ShortSearchPanelItemList = new ObservableCollection<ShortSearchPanelItemModel>();
            }

            ShortSearchPanelItemList_ForStr = new ObservableCollection<ShortSearchPanelItemModel>();

            if (VisSearchPanel == Visibility.Visible && !__GenSearchStr) {
                ShortPanelMaxWidth = -1;
                return;
            }
            foreach (var item in SearchPanelModel) {
                if (item.pVisibility == false)
                    continue;
                switch (item.pControl) {
                    case SearchControl.AgentCode:
                        AddShortItem(UcAgentCodeVM);
                        break;
                    case SearchControl.AgentCode2:
                        AddShortItem(UcAgentCodeVM2);
                        break;
                    case SearchControl.UsrId:
                        AddShortItem(UcStaffVM);
                        break;
                    case SearchControl.AgentListCode:
                        AddShortItem(UcAgentListVM);
                        break;
                    case SearchControl.Role:
                        // _keyStr += UcRoleVM.ToString();
                        AddShortItem(UcRoleVM);
                        break;
                    case SearchControl.CurrCode:
                        //CurrCode

                        string _desc = SysInfo.CurrencyList_All.Where(s => s.wCurrCode == wCurrCode).Select(s => s.wCName).FirstOrDefault();
                        AddShortItem(Lang.wCurrCode, _desc);
                        //ExchangeCurrCode
                        string _desc1 = SysInfo.CurrencyList_All.Where(s => s.wCurrCode == wToCurrCode).Select(s => s.wCName).FirstOrDefault();
                        AddShortItem(Lang.global_txtExchangeCurrCode, _desc1);
                        break;
                    case SearchControl.Location:
                        AddShortItem(Lang.wLocation, wLocation, LocationLst.OptionsAll);
                        break;
                    case SearchControl.Company:
                        AddShortItem(UcCompanyVM);
                        break;
                    case SearchControl.Company2:
                        AddShortItem(UcCompanyVM2);
                        break;
                    case SearchControl.Date:
                        AddShortItem(UcDateVM);
                        break;
                    case SearchControl.Date2:
                        AddShortItem(UcDate2VM);
                        break;
                    case SearchControl.Date3:
                        AddShortItem(UcDate3VM);
                        break;
                    case SearchControl.Date4:
                        AddShortItem(UcDate4VM);
                        break;
                    case SearchControl.DateTimePeriod:
                        AddShortItem(UcDateTimePeriodVM);
                        //  _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriodVM);
                        break;
                    case SearchControl.DateTimePeriod2:
                        AddShortItem(UcDateTimePeriod2VM);
                        // _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriod2VM);
                        break;
                    case SearchControl.DateTimePeriod3:
                        AddShortItem(UcDateTimePeriod3VM);
                        // _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriod3VM);
                        break;
                    case SearchControl.DateTimePeriod4:
                        AddShortItem(UcDateTimePeriod4VM);
                        // _ConfigStr += Get_UcDateTimePeriod_Config(item, UcDateTimePeriod4VM);
                        break;
                    case SearchControl.DateShift:
                        AddShortItem(UcDateShiftVM);
                        break;
                    case SearchControl.UcList1:
                        AddShortItem(UcList1VM);
                        // _ConfigStr += Get_UcList_Config(item, UcList1VM);
                        break;
                    case SearchControl.UcList2:
                        AddShortItem(UcList2VM);
                        // _ConfigStr += Get_UcList_Config(item, UcList2VM);
                        break;
                    case SearchControl.UcList3:
                        AddShortItem(UcList3VM);
                        //_ConfigStr += Get_UcList_Config(item, UcList3VM);
                        break;
                    case SearchControl.UcList4:
                        AddShortItem(UcList4VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList4VM);
                        break;
                    case SearchControl.UcList5:
                        AddShortItem(UcList5VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList6:
                        AddShortItem(UcList6VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList7:
                        AddShortItem(UcList7VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList8:
                        AddShortItem(UcList8VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList9:
                        AddShortItem(UcList9VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList10:
                        AddShortItem(UcList10VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList11:
                        AddShortItem(UcList11VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList12:
                        AddShortItem(UcList12VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList13:
                        AddShortItem(UcList13VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList14:
                        AddShortItem(UcList14VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList15:
                        AddShortItem(UcList15VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList16:
                        AddShortItem(UcList16VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList17:
                        AddShortItem(UcList17VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList18:
                        AddShortItem(UcList18VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList19:
                        AddShortItem(UcList19VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.UcList20:
                        AddShortItem(UcList20VM);
                        //  _ConfigStr += Get_UcList_Config(item, UcList5VM);
                        break;
                    case SearchControl.Text1:
                        // _ConfigStr += "wText" + "=" + wText1;                    
                        AddShortItem(wText1Text, wText1);
                        break;
                    case SearchControl.Text2:
                        //  _ConfigStr += "wText" + "=" + wText2;
                        AddShortItem(wText2Text, wText2);

                        break;
                    case SearchControl.Text3:
                        //  _ConfigStr += "wText" + "=" + wText3;
                        AddShortItem(wText3Text, wText3);
                        break;
                    case SearchControl.Text4:
                        //  _ConfigStr += "wText" + "=" + wText4;
                        AddShortItem(wText4Text, wText4);
                        break;
                    case SearchControl.Text5:
                        //  _ConfigStr += "wText" + "=" + wText5;                            
                        AddShortItem(wText5Text, wText5);
                        break;
                    case SearchControl.Text7:
                        //  _ConfigStr += "wText" + "=" + wText7;                            
                        AddShortItem(wText7Text, wText7);
                        break;
                    case SearchControl.CheckBox1:
                        //  _ConfigStr += "CheckValue" + "=" + wCheckBox1;
                        if (wCheckBox1 == "Y") {
                            AddShortItem("", wCheckBox1Text, wCheckBox1Content);
                        }

                        break;
                    case SearchControl.CheckBox2:
                        if (wCheckBox2 == "Y") {
                            AddShortItem("", wCheckBox2Text, wCheckBox2Content);
                        }

                        // _ConfigStr += "CheckValue" + "=" + wCheckBox2;
                        break;
                    case SearchControl.CheckBox3:
                        if (wCheckBox3 == "Y") {
                            AddShortItem("", wCheckBox3Text, wCheckBox3Content);
                        }
                        // _ConfigStr += "CheckValue" + "=" + wCheckBox3;
                        break;
                    case SearchControl.CheckBox4:
                        if (wCheckBox4 == "Y") {
                            AddShortItem("", wCheckBox4Text, wCheckBox4Content);
                        }
                        //  _ConfigStr += "CheckValue" + "=" + wCheckBox4;
                        break;
                    case SearchControl.CheckBox5:
                        if (wCheckBox5 == "Y") {
                            AddShortItem("", wCheckBox5Text, wCheckBox5Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox5;
                        break;
                    case SearchControl.CheckBox6:
                        if (wCheckBox6 == "Y") {
                            AddShortItem("", wCheckBox6Text, wCheckBox6Content);
                        }
                        // _ConfigStr += "CheckValue" + "=" + wCheckBox6;
                        break;
                    case SearchControl.CheckBox7:
                        if (wCheckBox7 == "Y") {
                            AddShortItem("", wCheckBox7Text, wCheckBox7Content);
                        }
                        // _ConfigStr += "CheckValue" + "=" + wCheckBox7;
                        break;
                    case SearchControl.CheckBox8:
                        if (wCheckBox8 == "Y") {
                            AddShortItem("", wCheckBox8Text, wCheckBox8Content);
                        }
                        //  _ConfigStr += "CheckValue" + "=" + wCheckBox8;
                        break;
                    case SearchControl.CheckBox9:
                        if (wCheckBox9 == "Y") {
                            AddShortItem("", wCheckBox9Text, wCheckBox9Content);
                        }
                        // _ConfigStr += "CheckValue" + "=" + wCheckBox9;
                        break;
                    case SearchControl.CheckBox10:
                        if (wCheckBox10 == "Y") {
                            AddShortItem("", wCheckBox10Text, wCheckBox10Content);
                        }
                        // _ConfigStr += "CheckValue" + "=" + wCheckBox10;
                        break;
                    case SearchControl.CheckBox11:
                        //  _ConfigStr += "CheckValue" + "=" + wCheckBox11;
                        if (wCheckBox11 == "Y") {
                            AddShortItem("", wCheckBox11Text, wCheckBox11Content);
                        }

                        break;
                    case SearchControl.CheckBox12:
                        if (wCheckBox12 == "Y") {
                            AddShortItem("", wCheckBox12Text, wCheckBox12Content);
                        }

                        // _ConfigStr += "CheckValue" + "=" + wCheckBox12;
                        break;
                    case SearchControl.CheckBox13:
                        if (wCheckBox13 == "Y") {
                            AddShortItem("", wCheckBox13Text, wCheckBox13Content);
                        }
                        // _ConfigStr += "CheckValue" + "=" + wCheckBox13;
                        break;
                    case SearchControl.CheckBox14:
                        if (wCheckBox14 == "Y") {
                            AddShortItem("", wCheckBox14Text, wCheckBox14Content);
                        }
                        //  _ConfigStr += "CheckValue" + "=" + wCheckBox14;
                        break;
                    case SearchControl.CheckBox15:
                        if (wCheckBox15 == "Y") {
                            AddShortItem("", wCheckBox15Text, wCheckBox15Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox15;
                        break;
                    case SearchControl.CheckBox16:
                        if (wCheckBox16 == "Y") {
                            AddShortItem("", wCheckBox16Text, wCheckBox16Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox16;
                        break;
                    case SearchControl.CheckBox17:
                        if (wCheckBox17 == "Y") {
                            AddShortItem("", wCheckBox17Text, wCheckBox17Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox17;
                        break;
                    case SearchControl.CheckBox18:
                        if (wCheckBox18 == "Y") {
                            AddShortItem("", wCheckBox18Text, wCheckBox18Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox18;
                        break;
                    case SearchControl.CheckBox19:
                        if (wCheckBox19 == "Y") {
                            AddShortItem("", wCheckBox19Text, wCheckBox19Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox19;
                        break;
                    case SearchControl.CheckBox20:
                        if (wCheckBox20 == "Y") {
                            AddShortItem("", wCheckBox20Text, wCheckBox20Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox20;
                        break;
                    case SearchControl.CheckBox21:
                        if (wCheckBox20 == "Y") {
                            AddShortItem("", wCheckBox21Text, wCheckBox21Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox21;
                        break;
                    case SearchControl.CheckBox22:
                        if (wCheckBox22 == "Y") {
                            AddShortItem("", wCheckBox22Text, wCheckBox22Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox22;
                        break;
                    case SearchControl.CheckBox23:
                        if (wCheckBox23 == "Y") {
                            AddShortItem("", wCheckBox23Text, wCheckBox23Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox23;
                        break;
                    case SearchControl.CheckBox24:
                        if (wCheckBox24 == "Y") {
                            AddShortItem("", wCheckBox24Text, wCheckBox24Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox24;
                        break;
                    case SearchControl.CheckBox25:
                        if (wCheckBox25 == "Y") {
                            AddShortItem("", wCheckBox25Text, wCheckBox25Content);
                        }
                        //_ConfigStr += "CheckValue" + "=" + wCheckBox25;
                        break;
                    case SearchControl.UcIntRange:
                        AddShortItem(UcIntRangeVM);
                        //  _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM);
                        break;
                    case SearchControl.UcIntRange2:
                        AddShortItem(UcIntRangeVM2);
                        //  _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM2);
                        break;
                    case SearchControl.UcIntRange3:
                        AddShortItem(UcIntRangeVM3);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM3);
                        break;
                    case SearchControl.UcIntRange4:
                        AddShortItem(UcIntRangeVM4);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM4);
                        break;
                    case SearchControl.UcIntRange5:
                        AddShortItem(UcIntRangeVM5);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM5);
                        break;
                    case SearchControl.UcIntRange6:
                        AddShortItem(UcIntRangeVM6);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM6);
                        break;
                    case SearchControl.UcIntRange7:
                        AddShortItem(UcIntRangeVM7);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM7);
                        break;
                    case SearchControl.UcIntRange8:
                        AddShortItem(UcIntRangeVM8);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM8);
                        break;
                    case SearchControl.UcIntRange9:
                        AddShortItem(UcIntRangeVM9);
                        //  _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM9);
                        break;
                    case SearchControl.UcIntRange10:
                        AddShortItem(UcIntRangeVM10);
                        //  _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM10);
                        break;
                    case SearchControl.UcIntRange11:
                        AddShortItem(UcIntRangeVM11);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM11);
                        break;
                    case SearchControl.UcIntRange12:
                        AddShortItem(UcIntRangeVM12);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM12);
                        break;
                    case SearchControl.UcIntRange13:
                        AddShortItem(UcIntRangeVM13);
                        // _ConfigStr += Get_UcIntRange_Config(item, UcIntRangeVM13);
                        break;
                    case SearchControl.UcCustomer:
                        AddShortItem(UcCustomerVM);
                        break;
                    case SearchControl.UcCustomerID:
                        AddShortItem(UcCustomerIDVM);
                        break;
                    case SearchControl.UcDepartment:
                        AddShortItem(UcDepartmentVM);
                        break;
                    case SearchControl.UcPhotoUpload:
                        AddShortItem(UcPhotoUploadVM.wTitle, UcPhotoUploadVM.wFilePath);
                        break;
                    case SearchControl.AutoCompleteTextBox1:
                        if ((SelectedAutoCompleteTB1?.Key ?? "0") != "0") {
                            AddShortItem(wAutoCompleteTB1, SelectedAutoCompleteTB1?.Title);
                        }
                        break;
                    case SearchControl.AutoCompleteTextBox2:
                        if ((SelectedAutoCompleteTB2?.Key ?? "0") != "0") {
                            AddShortItem(wAutoCompleteTB2, SelectedAutoCompleteTB2?.Title);
                        }
                        break;
                    case SearchControl.AutoCompleteTextBox3:
                        if ((SelectedAutoCompleteTB3?.Key ?? "0") != "0") {
                            AddShortItem(wAutoCompleteTB3, SelectedAutoCompleteTB3?.Title);
                        }
                        break;
                    //case SearchControl.UcPhotoUpload:
                    //    AddShortItem(UcPhotoUploadVM);
                    //    break;                   
                    default:
                        break;
                }
            }
            if (ShortSearchPanelItemList == null) {
                ShortSearchPanelItemList = new ObservableCollection<ShortSearchPanelItemModel>();
            }
            int _countIsReOptionButton = ShortSearchPanelItemList.Where(s => s.IsReOptionButton == true).Count();
            if (_countIsReOptionButton == 0) {
                ShortSearchPanelItemList.Add(new ShortSearchPanelItemModel() { IsReOptionButton = true });
            }

            if (!__GenSearchStr && Application.Current.MainWindow != null) {
                ShortPanelMaxWidth = Application.Current.MainWindow.ActualWidth - 150;

            }

        }

        public void ShowShortSearchPanel() {
            Set_VisSearchPanel(Visibility.Collapsed);
        }

        private void OnReOptionCommand() {
            VisSearchPanel = Visibility.Visible;
        }

        private void OnEnableRegisterCommand() {
            Action enableRegister = EnableRegister;
            if (EnableRegister != null) {
                enableRegister();
            }
        }

        public string GetSearchStr() {
            string _rtnStr = "";
            try {
                __GenSearchStr = true;
                SetShortSearchPanel();

                foreach (ShortSearchPanelItemModel item in ShortSearchPanelItemList_ForStr) {
                    _rtnStr = _rtnStr + item.Desc + " ";
                }
            } catch (Exception ex) {
                string _msg = ex.Message;

            } finally { __GenSearchStr = false; }



            return _rtnStr;
        }


        #region wLocation

        private string _wLocation;

        public string wLocation {
            get { return _wLocation ?? string.Empty; }
            set { Set(() => wLocation, ref _wLocation, value); }
        }

        public int SeqwLocation {
            get {
                return Get_Seq(SearchControl.Location);
            }
        }

        public Visibility NViswLocation {
            get {
                return Get_Vis(SearchControl.Location, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswLocation {
            get {
                return Get_Vis(SearchControl.Location, ParentPanel.AdvPanel);
            }
        }

        #endregion wLocation

        #region wDate

        public int SeqwDate {
            get {
                return Get_Seq(SearchControl.Date);
            }
        }

        public Visibility NViswDate {
            get {
                return Get_Vis(SearchControl.Date, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDate {
            get {
                return Get_Vis(SearchControl.Date, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateViewModel _UcDateVM;

        public UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Date).Any()) {
                    _UcDateVM = new UserControls.UcDateViewModel();

                    _UcDateVM.wYearText = Get_Record(SearchControl.Date).pDate_YearText;
                    _UcDateVM.wYearMthText = Get_Record(SearchControl.Date).pDate_YearMthText;
                    _UcDateVM.wDateText = Get_Record(SearchControl.Date).pDate_DateText;

                    _UcDateVM.IsShowDate = Get_Record(SearchControl.Date).pDateIsShowDate;
                    _UcDateVM.IsShowYearMth = Get_Record(SearchControl.Date).pDateIsShowYearMth;
                    _UcDateVM.IsShowYear = Get_Record(SearchControl.Date).pDateIsShowYear;
                }
                return _UcDateVM;
            }
        }

        #endregion wDate

        #region wDate2

        public int SeqwDate2 {
            get {
                return Get_Seq(SearchControl.Date2);
            }
        }

        public Visibility NViswDate2 {
            get {
                return Get_Vis(SearchControl.Date2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDate2 {
            get {
                return Get_Vis(SearchControl.Date2, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateViewModel _UcDate2VM;

        public UserControls.UcDateViewModel UcDate2VM {
            get {
                //Load when using control
                if (_UcDate2VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Date2).Any()) {
                    _UcDate2VM = new UserControls.UcDateViewModel();

                    _UcDate2VM.wYearText = Get_Record(SearchControl.Date2).pDate_YearText;
                    _UcDate2VM.wYearMthText = Get_Record(SearchControl.Date2).pDate_YearMthText;
                    _UcDate2VM.wDateText = Get_Record(SearchControl.Date2).pDate_DateText;

                    _UcDate2VM.IsShowDate = Get_Record(SearchControl.Date2).pDateIsShowDate;
                    _UcDate2VM.IsShowYearMth = Get_Record(SearchControl.Date2).pDateIsShowYearMth;
                    _UcDate2VM.IsShowYear = Get_Record(SearchControl.Date2).pDateIsShowYear;
                }
                return _UcDate2VM;
            }
        }

        #endregion wDate2

        #region wDate3

        public int SeqwDate3 {
            get {
                return Get_Seq(SearchControl.Date3);
            }
        }

        public Visibility NViswDate3 {
            get {
                return Get_Vis(SearchControl.Date3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDate3 {
            get {
                return Get_Vis(SearchControl.Date3, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateViewModel _UcDate3VM;

        public UserControls.UcDateViewModel UcDate3VM {
            get {
                //Load when using control
                if (_UcDate3VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Date3).Any()) {
                    _UcDate3VM = new UserControls.UcDateViewModel();

                    _UcDate3VM.wYearText = Get_Record(SearchControl.Date3).pDate_YearText;
                    _UcDate3VM.wYearMthText = Get_Record(SearchControl.Date3).pDate_YearMthText;
                    _UcDate3VM.wDateText = Get_Record(SearchControl.Date3).pDate_DateText;

                    _UcDate3VM.IsShowDate = Get_Record(SearchControl.Date3).pDateIsShowDate;
                    _UcDate3VM.IsShowYearMth = Get_Record(SearchControl.Date3).pDateIsShowYearMth;
                    _UcDate3VM.IsShowYear = Get_Record(SearchControl.Date3).pDateIsShowYear;
                }
                return _UcDate3VM;
            }
        }

        #endregion wDate3

        #region wDate4

        public int SeqwDate4 {
            get {
                return Get_Seq(SearchControl.Date4);
            }
        }

        public Visibility NViswDate4 {
            get {
                return Get_Vis(SearchControl.Date4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDate4 {
            get {
                return Get_Vis(SearchControl.Date4, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateViewModel _UcDate4VM;

        public UserControls.UcDateViewModel UcDate4VM {
            get {
                //Load when using control
                if (_UcDate4VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Date4).Any()) {
                    _UcDate4VM = new UserControls.UcDateViewModel();

                    _UcDate4VM.wYearText = Get_Record(SearchControl.Date4).pDate_YearText;
                    _UcDate4VM.wYearMthText = Get_Record(SearchControl.Date4).pDate_YearMthText;
                    _UcDate4VM.wDateText = Get_Record(SearchControl.Date4).pDate_DateText;

                    _UcDate4VM.IsShowDate = Get_Record(SearchControl.Date4).pDateIsShowDate;
                    _UcDate4VM.IsShowYearMth = Get_Record(SearchControl.Date4).pDateIsShowYearMth;
                    _UcDate4VM.IsShowYear = Get_Record(SearchControl.Date4).pDateIsShowYear;
                }
                return _UcDate4VM;
            }
        }

        #endregion wDate4

        #region wDateTimePeriod

        public int SeqwDateTimePeriod {
            get {
                return Get_Seq(SearchControl.DateTimePeriod);
            }
        }

        public Visibility NViswDateTimePeriod {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateTimePeriodViewModel _UcDateTimePeriodVM;

        public UserControls.UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get {
                //Load when using control
                if (_UcDateTimePeriodVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.DateTimePeriod).Any()) {
                    _UcDateTimePeriodVM = new UserControls.UcDateTimePeriodViewModel();

                    _UcDateTimePeriodVM.txtDate = Get_Record(SearchControl.DateTimePeriod).pDatePeriod_txtDatePeriod;
                    _UcDateTimePeriodVM.IsShowDateShift = Get_Record(SearchControl.DateTimePeriod).pDatePeriod_IsShowDateShift;
                    _UcDateTimePeriodVM.IsShowTime = Get_Record(SearchControl.DateTimePeriod).pDatePeriod_IsShowTime;
                    _UcDateTimePeriodVM.HasAllCompShift = Get_Record(SearchControl.DateTimePeriod).pDatePeriod_HasAllCompShift;
                }
                return _UcDateTimePeriodVM;
            }
        }

        #endregion wDateTimePeriod

        #region wDateTimePeriod2

        public int SeqwDateTimePeriod2 {
            get {
                return Get_Seq(SearchControl.DateTimePeriod2);
            }
        }

        public Visibility NViswDateTimePeriod2 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod2 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod2, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateTimePeriodViewModel _UcDateTimePeriod2VM;

        public UserControls.UcDateTimePeriodViewModel UcDateTimePeriod2VM {
            get {
                //Load when using control
                if (_UcDateTimePeriod2VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.DateTimePeriod2).Any()) {
                    _UcDateTimePeriod2VM = new UserControls.UcDateTimePeriodViewModel();

                    _UcDateTimePeriod2VM.txtDate = Get_Record(SearchControl.DateTimePeriod2).pDatePeriod_txtDatePeriod;
                    _UcDateTimePeriod2VM.IsShowDateShift = Get_Record(SearchControl.DateTimePeriod2).pDatePeriod_IsShowDateShift;
                    _UcDateTimePeriod2VM.IsShowTime = Get_Record(SearchControl.DateTimePeriod2).pDatePeriod_IsShowTime;
                    _UcDateTimePeriod2VM.HasAllCompShift = Get_Record(SearchControl.DateTimePeriod2).pDatePeriod_HasAllCompShift;
                }
                return _UcDateTimePeriod2VM;
            }
        }

        #endregion wDateTimePeriod2

        #region wDateTimePeriod3

        public int SeqwDateTimePeriod3 {
            get {
                return Get_Seq(SearchControl.DateTimePeriod3);
            }
        }

        public Visibility NViswDateTimePeriod3 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod3 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod3, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateTimePeriodViewModel _UcDateTimePeriod3VM;

        public UserControls.UcDateTimePeriodViewModel UcDateTimePeriod3VM {
            get {
                //Load when using control
                if (_UcDateTimePeriod3VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.DateTimePeriod3).Any()) {
                    _UcDateTimePeriod3VM = new UserControls.UcDateTimePeriodViewModel();

                    _UcDateTimePeriod3VM.txtDate = Get_Record(SearchControl.DateTimePeriod3).pDatePeriod_txtDatePeriod;
                    _UcDateTimePeriod3VM.IsShowDateShift = Get_Record(SearchControl.DateTimePeriod3).pDatePeriod_IsShowDateShift;
                    _UcDateTimePeriod3VM.IsShowTime = Get_Record(SearchControl.DateTimePeriod3).pDatePeriod_IsShowTime;
                    _UcDateTimePeriod3VM.HasAllCompShift = Get_Record(SearchControl.DateTimePeriod3).pDatePeriod_HasAllCompShift;
                }
                return _UcDateTimePeriod3VM;
            }
        }

        #endregion wDateTimePeriod3

        #region wDateTimePeriod4

        public int SeqwDateTimePeriod4 {
            get {
                return Get_Seq(SearchControl.DateTimePeriod4);
            }
        }

        public Visibility NViswDateTimePeriod4 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod4 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod4, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateTimePeriodViewModel _UcDateTimePeriod4VM;

        public UserControls.UcDateTimePeriodViewModel UcDateTimePeriod4VM {
            get {
                //Load when using control
                if (_UcDateTimePeriod4VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.DateTimePeriod4).Any()) {
                    _UcDateTimePeriod4VM = new UserControls.UcDateTimePeriodViewModel();

                    _UcDateTimePeriod4VM.txtDate = Get_Record(SearchControl.DateTimePeriod4).pDatePeriod_txtDatePeriod;
                    _UcDateTimePeriod4VM.IsShowDateShift = Get_Record(SearchControl.DateTimePeriod4).pDatePeriod_IsShowDateShift;
                    _UcDateTimePeriod4VM.IsShowTime = Get_Record(SearchControl.DateTimePeriod4).pDatePeriod_IsShowTime;
                    _UcDateTimePeriod4VM.HasAllCompShift = Get_Record(SearchControl.DateTimePeriod4).pDatePeriod_HasAllCompShift;
                }
                return _UcDateTimePeriod4VM;
            }
        }

        #endregion wDateTimePeriod4

        #region wDateShift

        public int SeqUcDateShift {
            get {
                return Get_Seq(SearchControl.DateShift);
            }
        }

        public Visibility NVisUcDateShift {
            get {
                return Get_Vis(SearchControl.DateShift, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcDateShift {
            get {
                return Get_Vis(SearchControl.DateShift, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDateShiftViewModel _UcDateShiftVM;

        public UserControls.UcDateShiftViewModel UcDateShiftVM {
            get {
                //Load when using control
                if (_UcDateShiftVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.DateShift).Any()) {
                    _UcDateShiftVM = new UserControls.UcDateShiftViewModel();

                    _UcDateShiftVM.wDateShiftText = Get_Record(SearchControl.DateShift).pDateShift_Text;
                }
                return _UcDateShiftVM;
            }
        }

        #endregion wDateShift

        #region wCompany

        public int SeqwCompany {
            get {
                return Get_Seq(SearchControl.Company);
            }
        }

        public Visibility NViswCompany {
            get {
                return Get_Vis(SearchControl.Company, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCompany {
            get {
                return Get_Vis(SearchControl.Company, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcCompanyViewModel _UcCompanyVM;

        public UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Company).Any()) {
                    _UcCompanyVM = new UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowLocation = Get_Record(SearchControl.Company).pCompIsShowLocation;
                    _UcCompanyVM.IsShowComp = Get_Record(SearchControl.Company).pCompIsShowComp;
                    _UcCompanyVM.IsShowCurrCode = Get_Record(SearchControl.Company).pCompIsShowCurrCode;
                    _UcCompanyVM.IsShowDropDownComp = Get_Record(SearchControl.Company).pCompIsShowDropDownComp;
                    _UcCompanyVM.IsShowAllCompany = Get_Record(SearchControl.Company).pCompIsShowAllCompany;
                    _UcCompanyVM.IsShowAllLocation = Get_Record(SearchControl.Company).pCompIsShowAllLocation;
                    _UcCompanyVM.IsShowBPlayCompany = Get_Record(SearchControl.Company).pCompIsShowBPlayCompany;
                    _UcCompanyVM.IsCompanyAll = Get_Record(SearchControl.Company).pIsCompanyAll;
                    _UcCompanyVM.IsShowChipCode = Get_Record(SearchControl.Company).pCompIsShowChipCode;
                    _UcCompanyVM.IsShowChipType = Get_Record(SearchControl.Company).pIsShowChipType;
                    _UcCompanyVM.IsShowPlayType = Get_Record(SearchControl.Company).pIsShowPlayType;
                    _UcCompanyVM.IsShowDoubleIdentity = Get_Record(SearchControl.Company).pIsShowDoubleIdentity;
                    _UcCompanyVM.IsShowAllCurrency = Get_Record(SearchControl.Company).pIsShowAllCurrency;
                }
                return _UcCompanyVM;
            }
        }

        #endregion wCompany

        #region wCompany2

        public int SeqwCompany2 {
            get {
                return Get_Seq(SearchControl.Company2);
            }
        }

        public Visibility NViswCompany2 {
            get {
                return Get_Vis(SearchControl.Company2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCompany2 {
            get {
                return Get_Vis(SearchControl.Company2, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcCompanyViewModel _UcCompanyVM2;

        public UserControls.UcCompanyViewModel UcCompanyVM2 {
            get {
                //Load when using control
                if (_UcCompanyVM2 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Company2).Any()) {
                    _UcCompanyVM2 = new UserControls.UcCompanyViewModel();
                    _UcCompanyVM2.IsShowLocation = Get_Record(SearchControl.Company2).pCompIsShowLocation;
                    _UcCompanyVM2.IsShowComp = Get_Record(SearchControl.Company2).pCompIsShowComp;
                    _UcCompanyVM2.IsShowCurrCode = Get_Record(SearchControl.Company2).pCompIsShowCurrCode;
                    _UcCompanyVM2.IsShowDropDownComp = Get_Record(SearchControl.Company2).pCompIsShowDropDownComp;
                    _UcCompanyVM2.IsShowAllCompany = Get_Record(SearchControl.Company2).pCompIsShowAllCompany;
                    _UcCompanyVM2.IsShowAllLocation = Get_Record(SearchControl.Company2).pCompIsShowAllLocation;
                    _UcCompanyVM2.IsCompanyAll = Get_Record(SearchControl.Company2).pIsCompanyAll;
                    _UcCompanyVM2.IsShowChipCode = Get_Record(SearchControl.Company2).pCompIsShowChipCode;
                    _UcCompanyVM2.IsShowChipType = Get_Record(SearchControl.Company2).pIsShowChipType;
                    _UcCompanyVM2.IsShowPlayType = Get_Record(SearchControl.Company2).pIsShowPlayType;
                    _UcCompanyVM2.IsShowDoubleIdentity = Get_Record(SearchControl.Company2).pIsShowDoubleIdentity;
                }
                return _UcCompanyVM2;
            }
        }

        #endregion wCompany2

        #region wAgentCode

        public int SeqwAgentCode {
            get {
                return Get_Seq(SearchControl.AgentCode);
            }
        }

        public Visibility NViswAgentCode {
            get {
                return Get_Vis(SearchControl.AgentCode, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswAgentCode {
            get {
                return Get_Vis(SearchControl.AgentCode, ParentPanel.AdvPanel);
            }
        }


        private UserControls.UcAgentViewModel _UcAgentCodeVM;

        public UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.AgentCode).Any()) {
                    _UcAgentCodeVM = new UserControls.UcAgentViewModel(__ParentFunctionCd);
                    _UcAgentCodeVM.IncludeTerminate = "I";
                    _UcAgentCodeVM.wAgentCodeText = Get_Record(SearchControl.AgentCode).pAgentCode_Text;
                    _UcAgentCodeVM.IncludeTerminate = "I";
                }
                return _UcAgentCodeVM;
            }
        }

        #endregion wAgentCode

        #region wAgentCode2

        public int SeqwAgentCode2 {
            get {
                return Get_Seq(SearchControl.AgentCode2);
            }
        }

        public Visibility NViswAgentCode2 {
            get {
                return Get_Vis(SearchControl.AgentCode2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswAgentCode2 {
            get {
                return Get_Vis(SearchControl.AgentCode2, ParentPanel.AdvPanel);
            }
        }
        private UserControls.UcAgentViewModel _UcAgentCodeVM2;

        public UserControls.UcAgentViewModel UcAgentCodeVM2 {
            get {
                //Load when using control
                if (_UcAgentCodeVM2 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.AgentCode2).Any()) {
                    _UcAgentCodeVM2 = new UserControls.UcAgentViewModel(__ParentFunctionCd);
                    _UcAgentCodeVM2.wAgentCodeText = Get_Record(SearchControl.AgentCode2).pAgentCode_Text;
                    _UcAgentCodeVM2.IncludeTerminate = "I";
                }
                return _UcAgentCodeVM2;
            }
        }

        #endregion wAgentCode2

        #region Staff
        public int SeqwUsrId {
            get {
                return Get_Seq(SearchControl.UsrId);
            }
        }

        public Visibility NViswUsrId {
            get {
                return Get_Vis(SearchControl.UsrId, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswUsrId {
            get {
                return Get_Vis(SearchControl.UsrId, ParentPanel.AdvPanel);
            }
        }


        private UserControls.UcStaffViewModel _UcStaffVM;

        public UserControls.UcStaffViewModel UcStaffVM {

            get {
                //Load when using control
                if (_UcStaffVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UsrId).Any()) {
                    _UcStaffVM = new UserControls.UcStaffViewModel();

                }
                return _UcStaffVM;
            }
        }
        #endregion

        #region wAgentCodeList
        public int SeqUcAgentList {
            get {
                return Get_Seq(SearchControl.AgentListCode);
            }
        }

        public Visibility NVisAgentList {
            get {
                return Get_Vis(SearchControl.AgentListCode, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisAgentList {
            get {
                return Get_Vis(SearchControl.AgentListCode, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcAgentListViewModel _UcAgentListVM;

        public UserControls.UcAgentListViewModel UcAgentListVM {
            get {
                //Load when using control
                if (_UcAgentListVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.AgentListCode).Any()) {
                    _UcAgentListVM = new UserControls.UcAgentListViewModel();
                    _UcAgentListVM.wAgentList_Text = Get_Record(SearchControl.AgentListCode).pAgentCode_Text;
                }
                return _UcAgentListVM;
            }
        }

        #endregion wAgentCodeList

        #region wRole

        public int SeqwRole {
            get {
                return Get_Seq(SearchControl.Role);
            }
        }

        public Visibility NViswRole {
            get {
                return Get_Vis(SearchControl.Role, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswRole {
            get {
                return Get_Vis(SearchControl.Role, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcRoleViewModel _UcRoleVM;

        public UserControls.UcRoleViewModel UcRoleVM {
            get {
                //Load when using control
                if (_UcRoleVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.Role).Any()) {
                    _UcRoleVM = new UserControls.UcRoleViewModel();
                }
                return _UcRoleVM;
            }
        }

        #endregion wRole

        #region wCurrCode

        private string __wCurrCode;

        public string wCurrCode {
            get { return __wCurrCode ?? string.Empty; }
            set { Set(() => wCurrCode, ref __wCurrCode, value); }
        }

        private string __wToCurrCode;

        public string wToCurrCode {
            get { return __wToCurrCode ?? string.Empty; }
            set { Set(() => wToCurrCode, ref __wToCurrCode, value); }
        }

        public int SeqwCurrCode {
            get {
                return Get_Seq(SearchControl.CurrCode);
            }
        }

        public Visibility NViswCurrCode {
            get {
                return Get_Vis(SearchControl.CurrCode, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCurrCode {
            get {
                return Get_Vis(SearchControl.CurrCode, ParentPanel.AdvPanel);
            }
        }

        #endregion wCurrCode

        #region UcList1

        public int SeqUcList1 {
            get {
                return Get_Seq(SearchControl.UcList1);
            }
        }

        public Visibility NVisUcList1 {
            get {
                return Get_Vis(SearchControl.UcList1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList1 {
            get {
                return Get_Vis(SearchControl.UcList1, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList1VM;

        public UserControls.UcListViewModel UcList1VM {
            get {
                //Load when using control
                if (_UcList1VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList1).Any()) {
                    _UcList1VM = new UserControls.UcListViewModel();

                    _UcList1VM.IsShowAllOption = Get_Record(SearchControl.UcList1).pUcList_IsShowAllOption;
                    _UcList1VM.ShowType = Get_Record(SearchControl.UcList1).pUcList_ShowType;
                    _UcList1VM.ItemListName = Get_Record(SearchControl.UcList1).pUcList_ItemListName;

                    _UcList1VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList1VM.IsShowAllOption == true) {
                        _UcList1VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList1).pUcList_ItemList) {
                        _UcList1VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList1).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList1VM.ItemList.Count > 0) {
                            _UcList1VM.SelectedItem = _UcList1VM.ItemList[0];
                        }
                    }

                    _UcList1VM.SelectionMode = Get_Record(SearchControl.UcList1).pUcList_SelectionMode;
                }
                return _UcList1VM;
            }
        }

        #endregion UcList1

        #region UcList2

        public int SeqUcList2 {
            get {
                return Get_Seq(SearchControl.UcList2);
            }
        }

        public Visibility NVisUcList2 {
            get {
                return Get_Vis(SearchControl.UcList2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList2 {
            get {
                return Get_Vis(SearchControl.UcList2, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList2VM;

        public UserControls.UcListViewModel UcList2VM {
            get {
                //Load when using control
                if (_UcList2VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList2).Any()) {
                    _UcList2VM = new UserControls.UcListViewModel();

                    _UcList2VM.IsShowAllOption = Get_Record(SearchControl.UcList2).pUcList_IsShowAllOption;
                    _UcList2VM.ShowType = Get_Record(SearchControl.UcList2).pUcList_ShowType;
                    _UcList2VM.ItemListName = Get_Record(SearchControl.UcList2).pUcList_ItemListName;
                    _UcList2VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList2VM.IsShowAllOption == true) {
                        _UcList2VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }
                    foreach (var item in Get_Record(SearchControl.UcList2).pUcList_ItemList) {
                        _UcList2VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList2).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList2VM.ItemList.Count > 0) {
                            _UcList2VM.SelectedItem = _UcList2VM.ItemList[0];
                        }
                    }
                    _UcList2VM.SelectionMode = Get_Record(SearchControl.UcList2).pUcList_SelectionMode;
                }
                return _UcList2VM;
            }
        }

        #endregion UcList2

        #region UcList3

        public int SeqUcList3 {
            get {
                return Get_Seq(SearchControl.UcList3);
            }
        }

        public Visibility NVisUcList3 {
            get {
                return Get_Vis(SearchControl.UcList3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList3 {
            get {
                return Get_Vis(SearchControl.UcList3, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList3VM;

        public UserControls.UcListViewModel UcList3VM {
            get {
                //Load when using control
                if (_UcList3VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList3).Any()) {
                    _UcList3VM = new UserControls.UcListViewModel();

                    _UcList3VM.IsShowAllOption = Get_Record(SearchControl.UcList3).pUcList_IsShowAllOption;
                    _UcList3VM.ShowType = Get_Record(SearchControl.UcList3).pUcList_ShowType;
                    _UcList3VM.ItemListName = Get_Record(SearchControl.UcList3).pUcList_ItemListName;
                    _UcList3VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList3VM.IsShowAllOption == true) {
                        _UcList3VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList3).pUcList_ItemList) {
                        _UcList3VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList3).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList3VM.ItemList.Count > 0) {
                            _UcList3VM.SelectedItem = _UcList3VM.ItemList[0];
                        }
                    }
                    _UcList3VM.SelectionMode = Get_Record(SearchControl.UcList3).pUcList_SelectionMode;
                }
                return _UcList3VM;
            }
        }

        #endregion UcList3

        #region UcList4

        public int SeqUcList4 {
            get {
                return Get_Seq(SearchControl.UcList4);
            }
        }

        public Visibility NVisUcList4 {
            get {
                return Get_Vis(SearchControl.UcList4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList4 {
            get {
                return Get_Vis(SearchControl.UcList4, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList4VM;

        public UserControls.UcListViewModel UcList4VM {
            get {
                //Load when using control
                if (_UcList4VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList4).Any()) {
                    _UcList4VM = new UserControls.UcListViewModel();

                    _UcList4VM.IsShowAllOption = Get_Record(SearchControl.UcList4).pUcList_IsShowAllOption;
                    _UcList4VM.ShowType = Get_Record(SearchControl.UcList4).pUcList_ShowType;
                    _UcList4VM.ItemListName = Get_Record(SearchControl.UcList4).pUcList_ItemListName;
                    _UcList4VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList4VM.IsShowAllOption == true) {
                        _UcList4VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList4).pUcList_ItemList) {
                        _UcList4VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList4).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList4VM.ItemList.Count > 0) {
                            _UcList4VM.SelectedItem = _UcList4VM.ItemList[0];
                        }
                    }
                    _UcList4VM.SelectionMode = Get_Record(SearchControl.UcList4).pUcList_SelectionMode;
                }
                return _UcList4VM;
            }
        }

        #endregion UcList4

        #region UcList5

        public int SeqUcList5 {
            get {
                return Get_Seq(SearchControl.UcList5);
            }
        }

        public Visibility NVisUcList5 {
            get {
                return Get_Vis(SearchControl.UcList5, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList5 {
            get {
                return Get_Vis(SearchControl.UcList5, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList5VM;

        public UserControls.UcListViewModel UcList5VM {
            get {
                //Load when using control
                if (_UcList5VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList5).Any()) {
                    _UcList5VM = new UserControls.UcListViewModel();

                    _UcList5VM.IsShowAllOption = Get_Record(SearchControl.UcList5).pUcList_IsShowAllOption;
                    _UcList5VM.ShowType = Get_Record(SearchControl.UcList5).pUcList_ShowType;
                    _UcList5VM.ItemListName = Get_Record(SearchControl.UcList5).pUcList_ItemListName;
                    _UcList5VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList5VM.IsShowAllOption == true) {
                        _UcList5VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList5).pUcList_ItemList) {
                        _UcList5VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList5).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList5VM.ItemList.Count > 0) {
                            _UcList5VM.SelectedItem = _UcList5VM.ItemList[0];
                        }
                    }
                    _UcList5VM.SelectionMode = Get_Record(SearchControl.UcList5).pUcList_SelectionMode;
                }
                return _UcList5VM;
            }
        }

        #endregion UcList5

        #region UcList6

        public int SeqUcList6 {
            get {
                return Get_Seq(SearchControl.UcList6);
            }
        }

        public Visibility NVisUcList6 {
            get {
                return Get_Vis(SearchControl.UcList6, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList6 {
            get {
                return Get_Vis(SearchControl.UcList6, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList6VM;

        public UserControls.UcListViewModel UcList6VM {
            get {
                //Load when using control
                if (_UcList6VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList6).Any()) {
                    _UcList6VM = new UserControls.UcListViewModel();

                    _UcList6VM.IsShowAllOption = Get_Record(SearchControl.UcList6).pUcList_IsShowAllOption;
                    _UcList6VM.ShowType = Get_Record(SearchControl.UcList6).pUcList_ShowType;
                    _UcList6VM.ItemListName = Get_Record(SearchControl.UcList6).pUcList_ItemListName;
                    _UcList6VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList6VM.IsShowAllOption == true) {
                        _UcList6VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList6).pUcList_ItemList) {
                        _UcList6VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList6).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList6VM.ItemList.Count > 0) {
                            _UcList6VM.SelectedItem = _UcList6VM.ItemList[0];
                        }
                    }
                    _UcList6VM.SelectionMode = Get_Record(SearchControl.UcList6).pUcList_SelectionMode;
                }
                return _UcList6VM;
            }
        }

        #endregion UcList6

        #region UcList7

        public int SeqUcList7 {
            get {
                return Get_Seq(SearchControl.UcList7);
            }
        }

        public Visibility NVisUcList7 {
            get {
                return Get_Vis(SearchControl.UcList7, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList7 {
            get {
                return Get_Vis(SearchControl.UcList7, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList7VM;

        public UserControls.UcListViewModel UcList7VM {
            get {
                //Load when using control
                if (_UcList7VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList7).Any()) {
                    _UcList7VM = new UserControls.UcListViewModel();

                    _UcList7VM.IsShowAllOption = Get_Record(SearchControl.UcList7).pUcList_IsShowAllOption;
                    _UcList7VM.ShowType = Get_Record(SearchControl.UcList7).pUcList_ShowType;
                    _UcList7VM.ItemListName = Get_Record(SearchControl.UcList7).pUcList_ItemListName;
                    _UcList7VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList7VM.IsShowAllOption == true) {
                        _UcList7VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList7).pUcList_ItemList) {
                        _UcList7VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList7).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList7VM.ItemList.Count > 0) {
                            _UcList7VM.SelectedItem = _UcList7VM.ItemList[0];
                        }
                    }
                    _UcList7VM.SelectionMode = Get_Record(SearchControl.UcList7).pUcList_SelectionMode;
                }
                return _UcList7VM;
            }
        }

        #endregion UcList7

        #region UcList8

        public int SeqUcList8 {
            get {
                return Get_Seq(SearchControl.UcList8);
            }
        }

        public Visibility NVisUcList8 {
            get {
                return Get_Vis(SearchControl.UcList8, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList8 {
            get {
                return Get_Vis(SearchControl.UcList8, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList8VM;

        public UserControls.UcListViewModel UcList8VM {
            get {
                //Load when using control
                if (_UcList8VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList8).Any()) {
                    _UcList8VM = new UserControls.UcListViewModel();

                    _UcList8VM.IsShowAllOption = Get_Record(SearchControl.UcList8).pUcList_IsShowAllOption;
                    _UcList8VM.ShowType = Get_Record(SearchControl.UcList8).pUcList_ShowType;
                    _UcList8VM.ItemListName = Get_Record(SearchControl.UcList8).pUcList_ItemListName;
                    _UcList8VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList8VM.IsShowAllOption == true) {
                        _UcList8VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList8).pUcList_ItemList) {
                        _UcList8VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList8).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList8VM.ItemList.Count > 0) {
                            _UcList8VM.SelectedItem = _UcList8VM.ItemList[0];
                        }
                    }
                    _UcList8VM.SelectionMode = Get_Record(SearchControl.UcList8).pUcList_SelectionMode;
                }
                return _UcList8VM;
            }
        }

        #endregion UcList8

        #region UcList9

        public int SeqUcList9 {
            get {
                return Get_Seq(SearchControl.UcList9);
            }
        }

        public Visibility NVisUcList9 {
            get {
                return Get_Vis(SearchControl.UcList9, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList9 {
            get {
                return Get_Vis(SearchControl.UcList9, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList9VM;

        public UserControls.UcListViewModel UcList9VM {
            get {
                //Load when using control
                if (_UcList9VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList9).Any()) {
                    _UcList9VM = new UserControls.UcListViewModel();

                    _UcList9VM.IsShowAllOption = Get_Record(SearchControl.UcList9).pUcList_IsShowAllOption;
                    _UcList9VM.ShowType = Get_Record(SearchControl.UcList9).pUcList_ShowType;
                    _UcList9VM.ItemListName = Get_Record(SearchControl.UcList9).pUcList_ItemListName;
                    _UcList9VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList9VM.IsShowAllOption == true) {
                        _UcList9VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList9).pUcList_ItemList) {
                        _UcList9VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList9).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList9VM.ItemList.Count > 0) {
                            _UcList9VM.SelectedItem = _UcList9VM.ItemList[0];
                        }
                    }
                    _UcList9VM.SelectionMode = Get_Record(SearchControl.UcList9).pUcList_SelectionMode;
                }
                return _UcList9VM;
            }
        }

        #endregion UcList9

        #region UcList10

        public int SeqUcList10 {
            get {
                return Get_Seq(SearchControl.UcList10);
            }
        }

        public Visibility NVisUcList10 {
            get {
                return Get_Vis(SearchControl.UcList10, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList10 {
            get {
                return Get_Vis(SearchControl.UcList10, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList10VM;

        public UserControls.UcListViewModel UcList10VM {
            get {
                //Load when using control
                if (_UcList10VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList10).Any()) {
                    _UcList10VM = new UserControls.UcListViewModel();

                    _UcList10VM.IsShowAllOption = Get_Record(SearchControl.UcList10).pUcList_IsShowAllOption;
                    _UcList10VM.ShowType = Get_Record(SearchControl.UcList10).pUcList_ShowType;
                    _UcList10VM.ItemListName = Get_Record(SearchControl.UcList10).pUcList_ItemListName;
                    _UcList10VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList10VM.IsShowAllOption == true) {
                        _UcList10VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList10).pUcList_ItemList) {
                        _UcList10VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList10).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList10VM.ItemList.Count > 0) {
                            _UcList10VM.SelectedItem = _UcList10VM.ItemList[0];
                        }
                    }
                    _UcList10VM.SelectionMode = Get_Record(SearchControl.UcList10).pUcList_SelectionMode;
                }
                return _UcList10VM;
            }
        }

        #endregion UcList10

        #region UcList11

        public int SeqUcList11 {
            get {
                return Get_Seq(SearchControl.UcList11);
            }
        }

        public Visibility NVisUcList11 {
            get {
                return Get_Vis(SearchControl.UcList11, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList11 {
            get {
                return Get_Vis(SearchControl.UcList11, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList11VM;

        public UserControls.UcListViewModel UcList11VM {
            get {
                //Load when using control
                if (_UcList11VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList11).Any()) {
                    _UcList11VM = new UserControls.UcListViewModel();

                    _UcList11VM.IsShowAllOption = Get_Record(SearchControl.UcList11).pUcList_IsShowAllOption;
                    _UcList11VM.ShowType = Get_Record(SearchControl.UcList11).pUcList_ShowType;
                    _UcList11VM.ItemListName = Get_Record(SearchControl.UcList11).pUcList_ItemListName;
                    _UcList11VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList11VM.IsShowAllOption == true) {
                        _UcList11VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList11).pUcList_ItemList) {
                        _UcList11VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList11).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList11VM.ItemList.Count > 0) {
                            _UcList11VM.SelectedItem = _UcList11VM.ItemList[0];
                        }
                    }
                    _UcList11VM.SelectionMode = Get_Record(SearchControl.UcList11).pUcList_SelectionMode;
                }
                return _UcList11VM;
            }
        }

        #endregion UcList11

        #region UcList12

        public int SeqUcList12 {
            get {
                return Get_Seq(SearchControl.UcList12);
            }
        }

        public Visibility NVisUcList12 {
            get {
                return Get_Vis(SearchControl.UcList12, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList12 {
            get {
                return Get_Vis(SearchControl.UcList12, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList12VM;

        public UserControls.UcListViewModel UcList12VM {
            get {
                //Load when using control
                if (_UcList12VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList12).Any()) {
                    _UcList12VM = new UserControls.UcListViewModel();

                    _UcList12VM.IsShowAllOption = Get_Record(SearchControl.UcList12).pUcList_IsShowAllOption;
                    _UcList12VM.ShowType = Get_Record(SearchControl.UcList12).pUcList_ShowType;
                    _UcList12VM.ItemListName = Get_Record(SearchControl.UcList12).pUcList_ItemListName;
                    _UcList12VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList12VM.IsShowAllOption == true) {
                        _UcList12VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList12).pUcList_ItemList) {
                        _UcList12VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList12).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList12VM.ItemList.Count > 0) {
                            _UcList12VM.SelectedItem = _UcList12VM.ItemList[0];
                        }
                    }
                    _UcList12VM.SelectionMode = Get_Record(SearchControl.UcList12).pUcList_SelectionMode;
                }
                return _UcList12VM;
            }
        }

        #endregion UcList12

        #region UcList13

        public int SeqUcList13 {
            get {
                return Get_Seq(SearchControl.UcList13);
            }
        }

        public Visibility NVisUcList13 {
            get {
                return Get_Vis(SearchControl.UcList13, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList13 {
            get {
                return Get_Vis(SearchControl.UcList13, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList13VM;

        public UserControls.UcListViewModel UcList13VM {
            get {
                //Load when using control
                if (_UcList13VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList13).Any()) {
                    _UcList13VM = new UserControls.UcListViewModel();

                    _UcList13VM.IsShowAllOption = Get_Record(SearchControl.UcList13).pUcList_IsShowAllOption;
                    _UcList13VM.ShowType = Get_Record(SearchControl.UcList13).pUcList_ShowType;
                    _UcList13VM.ItemListName = Get_Record(SearchControl.UcList13).pUcList_ItemListName;
                    _UcList13VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList13VM.IsShowAllOption == true) {
                        _UcList13VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList13).pUcList_ItemList) {
                        _UcList13VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList13).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList13VM.ItemList.Count > 0) {
                            _UcList13VM.SelectedItem = _UcList13VM.ItemList[0];
                        }
                    }
                    _UcList13VM.SelectionMode = Get_Record(SearchControl.UcList13).pUcList_SelectionMode;
                }
                return _UcList13VM;
            }
        }

        #endregion UcList13

        #region UcList14

        public int SeqUcList14 {
            get {
                return Get_Seq(SearchControl.UcList14);
            }
        }

        public Visibility NVisUcList14 {
            get {
                return Get_Vis(SearchControl.UcList14, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList14 {
            get {
                return Get_Vis(SearchControl.UcList14, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList14VM;

        public UserControls.UcListViewModel UcList14VM {
            get {
                //Load when using control
                if (_UcList14VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList14).Any()) {
                    _UcList14VM = new UserControls.UcListViewModel();

                    _UcList14VM.IsShowAllOption = Get_Record(SearchControl.UcList14).pUcList_IsShowAllOption;
                    _UcList14VM.ShowType = Get_Record(SearchControl.UcList14).pUcList_ShowType;
                    _UcList14VM.ItemListName = Get_Record(SearchControl.UcList14).pUcList_ItemListName;
                    _UcList14VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList14VM.IsShowAllOption == true) {
                        _UcList14VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList14).pUcList_ItemList) {
                        _UcList14VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList14).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList14VM.ItemList.Count > 0) {
                            _UcList14VM.SelectedItem = _UcList14VM.ItemList[0];
                        }
                    }
                    _UcList14VM.SelectionMode = Get_Record(SearchControl.UcList14).pUcList_SelectionMode;
                }
                return _UcList14VM;
            }
        }

        #endregion UcList14

        #region UcList15

        public int SeqUcList15 {
            get {
                return Get_Seq(SearchControl.UcList15);
            }
        }

        public Visibility NVisUcList15 {
            get {
                return Get_Vis(SearchControl.UcList15, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList15 {
            get {
                return Get_Vis(SearchControl.UcList15, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList15VM;

        public UserControls.UcListViewModel UcList15VM {
            get {
                //Load when using control
                if (_UcList15VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList15).Any()) {
                    _UcList15VM = new UserControls.UcListViewModel();

                    _UcList15VM.IsShowAllOption = Get_Record(SearchControl.UcList15).pUcList_IsShowAllOption;
                    _UcList15VM.ShowType = Get_Record(SearchControl.UcList15).pUcList_ShowType;
                    _UcList15VM.ItemListName = Get_Record(SearchControl.UcList15).pUcList_ItemListName;
                    _UcList15VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList15VM.IsShowAllOption == true) {
                        _UcList15VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList15).pUcList_ItemList) {
                        _UcList15VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList15).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList15VM.ItemList.Count > 0) {
                            _UcList15VM.SelectedItem = _UcList15VM.ItemList[0];
                        }
                    }
                    _UcList15VM.SelectionMode = Get_Record(SearchControl.UcList15).pUcList_SelectionMode;
                }
                return _UcList15VM;
            }
        }

        #endregion UcList15

        #region UcList16

        public int SeqUcList16 {
            get {
                return Get_Seq(SearchControl.UcList16);
            }
        }

        public Visibility NVisUcList16 {
            get {
                return Get_Vis(SearchControl.UcList16, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList16 {
            get {
                return Get_Vis(SearchControl.UcList16, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList16VM;

        public UserControls.UcListViewModel UcList16VM {
            get {
                //Load when using control
                if (_UcList16VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList16).Any()) {
                    _UcList16VM = new UserControls.UcListViewModel();

                    _UcList16VM.IsShowAllOption = Get_Record(SearchControl.UcList16).pUcList_IsShowAllOption;
                    _UcList16VM.ShowType = Get_Record(SearchControl.UcList16).pUcList_ShowType;
                    _UcList16VM.ItemListName = Get_Record(SearchControl.UcList16).pUcList_ItemListName;
                    _UcList16VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList16VM.IsShowAllOption == true) {
                        _UcList16VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList16).pUcList_ItemList) {
                        _UcList16VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList16).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList16VM.ItemList.Count > 0) {
                            _UcList16VM.SelectedItem = _UcList16VM.ItemList[0];
                        }
                    }
                    _UcList16VM.SelectionMode = Get_Record(SearchControl.UcList16).pUcList_SelectionMode;
                }
                return _UcList16VM;
            }
        }

        #endregion UcList16

        #region UcList17

        public int SeqUcList17 {
            get {
                return Get_Seq(SearchControl.UcList17);
            }
        }

        public Visibility NVisUcList17 {
            get {
                return Get_Vis(SearchControl.UcList17, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList17 {
            get {
                return Get_Vis(SearchControl.UcList17, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList17VM;

        public UserControls.UcListViewModel UcList17VM {
            get {
                //Load when using control
                if (_UcList17VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList17).Any()) {
                    _UcList17VM = new UserControls.UcListViewModel();

                    _UcList17VM.IsShowAllOption = Get_Record(SearchControl.UcList17).pUcList_IsShowAllOption;
                    _UcList17VM.ShowType = Get_Record(SearchControl.UcList17).pUcList_ShowType;
                    _UcList17VM.ItemListName = Get_Record(SearchControl.UcList17).pUcList_ItemListName;
                    _UcList17VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList17VM.IsShowAllOption == true) {
                        _UcList17VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList17).pUcList_ItemList) {
                        _UcList17VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList17).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList17VM.ItemList.Count > 0) {
                            _UcList17VM.SelectedItem = _UcList17VM.ItemList[0];
                        }
                    }
                    _UcList17VM.SelectionMode = Get_Record(SearchControl.UcList17).pUcList_SelectionMode;
                }
                return _UcList17VM;
            }
        }

        #endregion UcList17

        #region UcList18

        public int SeqUcList18 {
            get {
                return Get_Seq(SearchControl.UcList18);
            }
        }

        public Visibility NVisUcList18 {
            get {
                return Get_Vis(SearchControl.UcList18, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList18 {
            get {
                return Get_Vis(SearchControl.UcList18, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList18VM;

        public UserControls.UcListViewModel UcList18VM {
            get {
                //Load when using control
                if (_UcList18VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList18).Any()) {
                    _UcList18VM = new UserControls.UcListViewModel();

                    _UcList18VM.IsShowAllOption = Get_Record(SearchControl.UcList18).pUcList_IsShowAllOption;
                    _UcList18VM.ShowType = Get_Record(SearchControl.UcList18).pUcList_ShowType;
                    _UcList18VM.ItemListName = Get_Record(SearchControl.UcList18).pUcList_ItemListName;
                    _UcList18VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList18VM.IsShowAllOption == true) {
                        _UcList18VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList18).pUcList_ItemList) {
                        _UcList18VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList18).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList18VM.ItemList.Count > 0) {
                            _UcList18VM.SelectedItem = _UcList18VM.ItemList[0];
                        }
                    }
                    _UcList18VM.SelectionMode = Get_Record(SearchControl.UcList18).pUcList_SelectionMode;
                }
                return _UcList18VM;
            }
        }

        #endregion UcList18

        #region UcList19

        public int SeqUcList19 {
            get {
                return Get_Seq(SearchControl.UcList19);
            }
        }

        public Visibility NVisUcList19 {
            get {
                return Get_Vis(SearchControl.UcList19, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList19 {
            get {
                return Get_Vis(SearchControl.UcList19, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList19VM;

        public UserControls.UcListViewModel UcList19VM {
            get {
                //Load when using control
                if (_UcList19VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList19).Any()) {
                    _UcList19VM = new UserControls.UcListViewModel();

                    _UcList19VM.IsShowAllOption = Get_Record(SearchControl.UcList19).pUcList_IsShowAllOption;
                    _UcList19VM.ShowType = Get_Record(SearchControl.UcList19).pUcList_ShowType;
                    _UcList19VM.ItemListName = Get_Record(SearchControl.UcList19).pUcList_ItemListName;
                    _UcList19VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList19VM.IsShowAllOption == true) {
                        _UcList19VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList19).pUcList_ItemList) {
                        _UcList19VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList19).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList19VM.ItemList.Count > 0) {
                            _UcList19VM.SelectedItem = _UcList19VM.ItemList[0];
                        }
                    }
                    _UcList19VM.SelectionMode = Get_Record(SearchControl.UcList19).pUcList_SelectionMode;
                }
                return _UcList19VM;
            }
        }

        #endregion UcList19

        #region UcList20

        public int SeqUcList20 {
            get {
                return Get_Seq(SearchControl.UcList20);
            }
        }

        public Visibility NVisUcList20 {
            get {
                return Get_Vis(SearchControl.UcList20, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList20 {
            get {
                return Get_Vis(SearchControl.UcList20, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcListViewModel _UcList20VM;

        public UserControls.UcListViewModel UcList20VM {
            get {
                //Load when using control
                if (_UcList20VM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcList20).Any()) {
                    _UcList20VM = new UserControls.UcListViewModel();

                    _UcList20VM.IsShowAllOption = Get_Record(SearchControl.UcList20).pUcList_IsShowAllOption;
                    _UcList20VM.ShowType = Get_Record(SearchControl.UcList20).pUcList_ShowType;
                    _UcList20VM.ItemListName = Get_Record(SearchControl.UcList20).pUcList_ItemListName;
                    _UcList20VM.ItemList = new List<Share.Models.Option>();
                    if (_UcList20VM.IsShowAllOption == true) {
                        _UcList20VM.ItemList.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                    }

                    foreach (var item in Get_Record(SearchControl.UcList20).pUcList_ItemList) {
                        _UcList20VM.ItemList.Add((Share.Models.Option)Share.Utils.CloneObject(item));
                    }
                    if (Get_Record(SearchControl.UcList20).pUcList_SelectionMode != SelectionMode.Multiple) {
                        if (_UcList20VM.ItemList.Count > 0) {
                            _UcList20VM.SelectedItem = _UcList20VM.ItemList[0];
                        }
                    }
                    _UcList20VM.SelectionMode = Get_Record(SearchControl.UcList20).pUcList_SelectionMode;
                }
                return _UcList20VM;
            }
        }

        #endregion UcList20

        #region wText1

        private string _wText1 = string.Empty;
        public string wText1 {
            get { return _wText1; }
            set { Set(() => wText1, ref _wText1, value); }
        }

        public string wText1Text {
            get { return Get_Record(SearchControl.Text1).pText_Text; }
        }

        public int SeqwText1 {
            get {
                return Get_Seq(SearchControl.Text1);
            }
        }

        public MaskType wText1MaskType {
            get { return Get_Record(SearchControl.Text1).pText_MaskType; }
        }

        public int wText1MaxLength {
            get { return Get_Record(SearchControl.Text1).pText_MaxLength; }
        }

        public Visibility NViswText1 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText1 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText1Casing {
            get {
                switch (Get_Record(SearchControl.Text1).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText1TextExt {
            get { return Get_Record(SearchControl.Text1).pText_Text_Ext; }
        }

        public bool IsEnableText1 {
            get { return Get_Enable(SearchControl.Text1); }
        }

        #endregion wText1

        #region wText2

        private string _wText2 = string.Empty;
        public string wText2 {
            get { return _wText2; }
            set { Set(() => wText2, ref _wText2, value); }
        }

        public string wText2Text {
            get { return Get_Record(SearchControl.Text2).pText_Text; }
        }

        public int SeqwText2 {
            get {
                return Get_Seq(SearchControl.Text2);
            }
        }

        public Visibility NViswText2 {
            get {
                return Get_Vis(SearchControl.Text2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText2 {
            get {
                return Get_Vis(SearchControl.Text2, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText2Casing {
            get {
                switch (Get_Record(SearchControl.Text2).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText2TextExt {
            get { return Get_Record(SearchControl.Text2).pText_Text_Ext; }
        }

        #endregion wText2

        #region wText3

        private string _wText3 = string.Empty;
        public string wText3 {
            get { return _wText3; }
            set { Set(() => wText3, ref _wText3, value); }
        }

        public string wText3Text {
            get { return Get_Record(SearchControl.Text3).pText_Text; }
        }

        public int SeqwText3 {
            get {
                return Get_Seq(SearchControl.Text3);
            }
        }

        public Visibility NViswText3 {
            get {
                return Get_Vis(SearchControl.Text3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText3 {
            get {
                return Get_Vis(SearchControl.Text3, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText3Casing {
            get {
                switch (Get_Record(SearchControl.Text3).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText3TextExt {
            get { return Get_Record(SearchControl.Text3).pText_Text_Ext; }
        }

        #endregion wText3

        #region wText4

        private string _wText4 = string.Empty;
        public string wText4 {
            get { return _wText4; }
            set { Set(() => wText4, ref _wText4, value); }
        }

        public string wText4Text {
            get { return Get_Record(SearchControl.Text4).pText_Text; }
        }

        public int SeqwText4 {
            get {
                return Get_Seq(SearchControl.Text4);
            }
        }

        public Visibility NViswText4 {
            get {
                return Get_Vis(SearchControl.Text4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText4 {
            get {
                return Get_Vis(SearchControl.Text4, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText4Casing {
            get {
                switch (Get_Record(SearchControl.Text4).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText4TextExt {
            get { return Get_Record(SearchControl.Text4).pText_Text_Ext; }
        }

        #endregion wText4

        #region wText5

        private string _wText5 = string.Empty;
        public string wText5 {
            get { return _wText5; }
            set { Set(() => wText5, ref _wText5, value); }
        }

        public string wText5Text {
            get { return Get_Record(SearchControl.Text5).pText_Text; }
        }

        public int SeqwText5 {
            get {
                return Get_Seq(SearchControl.Text5);
            }
        }

        public Visibility NViswText5 {
            get {
                return Get_Vis(SearchControl.Text5, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText5 {
            get {
                return Get_Vis(SearchControl.Text5, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText5Casing {
            get {
                switch (Get_Record(SearchControl.Text5).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText5TextExt {
            get { return Get_Record(SearchControl.Text5).pText_Text_Ext; }
        }

        #endregion wText5

        #region wText6

        private string _wText6 = string.Empty;
        public string wText6 {
            get { return _wText6; }
            set { Set(() => wText6, ref _wText6, value); }
        }

        public string wText6Text {
            get { return Get_Record(SearchControl.Text6).pText_Text; }
        }

        public int SeqwText6 {
            get {
                return Get_Seq(SearchControl.Text6);
            }
        }

        public Visibility NViswText6 {
            get {
                return Get_Vis(SearchControl.Text6, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText6 {
            get {
                return Get_Vis(SearchControl.Text6, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText6Casing {
            get {
                switch (Get_Record(SearchControl.Text6).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText6TextExt {
            get { return Get_Record(SearchControl.Text6).pText_Text_Ext; }
        }

        public RelayCommand EnableRegisterCommand {
            get {
                return new RelayCommand(OnEnableRegisterCommand);
            }
        }

        public Action EnableRegister;

        #endregion wText6

        #region wText7

        private string _wText7 = string.Empty;
        public string wText7 {
            get { return _wText7; }
            set { Set(() => wText7, ref _wText7, value); }
        }

        public string wText7Text {
            get { return Get_Record(SearchControl.Text7).pText_Text; }
        }

        public int SeqwText7 {
            get {
                return Get_Seq(SearchControl.Text7);
            }
        }

        public Visibility NViswText7 {
            get {
                return Get_Vis(SearchControl.Text7, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText7 {
            get {
                return Get_Vis(SearchControl.Text7, ParentPanel.AdvPanel);
            }
        }

        public CharacterCasing wText7Casing {
            get {
                switch (Get_Record(SearchControl.Text7).pText_Type) {
                    case TextType.UPPER:
                        return CharacterCasing.Upper;
                    case TextType.LOWER:
                        return CharacterCasing.Lower;
                }
                return CharacterCasing.Normal;
            }
        }

        public string wText7TextExt {
            get { return Get_Record(SearchControl.Text7).pText_Text_Ext; }
        }

        #endregion wText7

        #region wCheckBox1

        private string _wCheckBox1 = "N";
        public string wCheckBox1 {
            get { return _wCheckBox1; }
            set { Set(() => wCheckBox1, ref _wCheckBox1, value); }
        }

        public string wCheckBox1Text {
            get { return Get_Record(SearchControl.CheckBox1).pCheckBox_Text; }
        }

        public string wCheckBox1Content {
            get { return Get_Record(SearchControl.CheckBox1).pCheckBox_Content; }
        }

        public int SeqwCheckBox1 {
            get {
                return Get_Seq(SearchControl.CheckBox1);
            }
        }

        public Visibility NViswCheckBox1 {
            get {
                return Get_Vis(SearchControl.CheckBox1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox1 {
            get {
                return Get_Vis(SearchControl.CheckBox1, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox1

        #region wCheckBox2

        private string _wCheckBox2 = "N";
        public string wCheckBox2 {
            get { return _wCheckBox2; }
            set { Set(() => wCheckBox2, ref _wCheckBox2, value); }
        }

        public string wCheckBox2Text {
            get { return Get_Record(SearchControl.CheckBox2).pCheckBox_Text; }
        }

        public string wCheckBox2Content {
            get { return Get_Record(SearchControl.CheckBox2).pCheckBox_Content; }
        }

        public int SeqwCheckBox2 {
            get {
                return Get_Seq(SearchControl.CheckBox2);
            }
        }

        public Visibility NViswCheckBox2 {
            get {
                return Get_Vis(SearchControl.CheckBox2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox2 {
            get {
                return Get_Vis(SearchControl.CheckBox2, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox2

        #region wCheckBox3

        private string _wCheckBox3 = "N";
        public string wCheckBox3 {
            get { return _wCheckBox3; }
            set { Set(() => wCheckBox3, ref _wCheckBox3, value); }
        }

        public string wCheckBox3Text {
            get { return Get_Record(SearchControl.CheckBox3).pCheckBox_Text; }
        }

        public string wCheckBox3Content {
            get { return Get_Record(SearchControl.CheckBox3).pCheckBox_Content; }
        }

        public int SeqwCheckBox3 {
            get {
                return Get_Seq(SearchControl.CheckBox3);
            }
        }

        public Visibility NViswCheckBox3 {
            get {
                return Get_Vis(SearchControl.CheckBox3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox3 {
            get {
                return Get_Vis(SearchControl.CheckBox3, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox3

        #region wCheckBox4

        private string _wCheckBox4 = "N";
        public string wCheckBox4 {
            get { return _wCheckBox4; }
            set { Set(() => wCheckBox4, ref _wCheckBox4, value); }
        }

        public string wCheckBox4Text {
            get { return Get_Record(SearchControl.CheckBox4).pCheckBox_Text; }
        }

        public string wCheckBox4Content {
            get { return Get_Record(SearchControl.CheckBox4).pCheckBox_Content; }
        }

        public int SeqwCheckBox4 {
            get {
                return Get_Seq(SearchControl.CheckBox4);
            }
        }

        public Visibility NViswCheckBox4 {
            get {
                return Get_Vis(SearchControl.CheckBox4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox4 {
            get {
                return Get_Vis(SearchControl.CheckBox4, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox4

        #region wCheckBox5

        private string _wCheckBox5 = "N";
        public string wCheckBox5 {
            get { return _wCheckBox5; }
            set { Set(() => wCheckBox5, ref _wCheckBox5, value); }
        }

        public string wCheckBox5Text {
            get { return Get_Record(SearchControl.CheckBox5).pCheckBox_Text; }
        }

        public string wCheckBox5Content {
            get { return Get_Record(SearchControl.CheckBox5).pCheckBox_Content; }
        }

        public int SeqwCheckBox5 {
            get {
                return Get_Seq(SearchControl.CheckBox5);
            }
        }

        public Visibility NViswCheckBox5 {
            get {
                return Get_Vis(SearchControl.CheckBox5, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox5 {
            get {
                return Get_Vis(SearchControl.CheckBox5, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox5

        #region wCheckBox6

        private string _wCheckBox6 = "N";
        public string wCheckBox6 {
            get { return _wCheckBox6; }
            set { Set(() => wCheckBox6, ref _wCheckBox6, value); }
        }

        public string wCheckBox6Text {
            get { return Get_Record(SearchControl.CheckBox6).pCheckBox_Text; }
        }

        public string wCheckBox6Content {
            get { return Get_Record(SearchControl.CheckBox6).pCheckBox_Content; }
        }

        public int SeqwCheckBox6 {
            get {
                return Get_Seq(SearchControl.CheckBox6);
            }
        }

        public Visibility NViswCheckBox6 {
            get {
                return Get_Vis(SearchControl.CheckBox6, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox6 {
            get {
                return Get_Vis(SearchControl.CheckBox6, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox6

        #region wCheckBox7

        private string _wCheckBox7 = "N";
        public string wCheckBox7 {
            get { return _wCheckBox7; }
            set { Set(() => wCheckBox7, ref _wCheckBox7, value); }
        }

        public string wCheckBox7Text {
            get { return Get_Record(SearchControl.CheckBox7).pCheckBox_Text; }
        }

        public string wCheckBox7Content {
            get { return Get_Record(SearchControl.CheckBox7).pCheckBox_Content; }
        }

        public int SeqwCheckBox7 {
            get {
                return Get_Seq(SearchControl.CheckBox7);
            }
        }

        public Visibility NViswCheckBox7 {
            get {
                return Get_Vis(SearchControl.CheckBox7, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox7 {
            get {
                return Get_Vis(SearchControl.CheckBox7, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox7

        #region wCheckBox8

        private string _wCheckBox8 = "N";
        public string wCheckBox8 {
            get { return _wCheckBox8; }
            set { Set(() => wCheckBox8, ref _wCheckBox8, value); }
        }

        public string wCheckBox8Text {
            get { return Get_Record(SearchControl.CheckBox8).pCheckBox_Text; }
        }

        public string wCheckBox8Content {
            get { return Get_Record(SearchControl.CheckBox8).pCheckBox_Content; }
        }

        public int SeqwCheckBox8 {
            get {
                return Get_Seq(SearchControl.CheckBox8);
            }
        }

        public Visibility NViswCheckBox8 {
            get {
                return Get_Vis(SearchControl.CheckBox8, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox8 {
            get {
                return Get_Vis(SearchControl.CheckBox8, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox8

        #region wCheckBox9

        private string _wCheckBox9 = "N";
        public string wCheckBox9 {
            get { return _wCheckBox9; }
            set { Set(() => wCheckBox9, ref _wCheckBox9, value); }
        }

        public string wCheckBox9Text {
            get { return Get_Record(SearchControl.CheckBox9).pCheckBox_Text; }
        }

        public string wCheckBox9Content {
            get { return Get_Record(SearchControl.CheckBox9).pCheckBox_Content; }
        }

        public int SeqwCheckBox9 {
            get {
                return Get_Seq(SearchControl.CheckBox9);
            }
        }

        public Visibility NViswCheckBox9 {
            get {
                return Get_Vis(SearchControl.CheckBox9, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox9 {
            get {
                return Get_Vis(SearchControl.CheckBox9, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox9

        #region wCheckBox10

        private string _wCheckBox10 = "N";
        public string wCheckBox10 {
            get { return _wCheckBox10; }
            set { Set(() => wCheckBox10, ref _wCheckBox10, value); }
        }

        public string wCheckBox10Text {
            get { return Get_Record(SearchControl.CheckBox10).pCheckBox_Text; }
        }

        public string wCheckBox10Content {
            get { return Get_Record(SearchControl.CheckBox10).pCheckBox_Content; }
        }

        public int SeqwCheckBox10 {
            get {
                return Get_Seq(SearchControl.CheckBox10);
            }
        }

        public Visibility NViswCheckBox10 {
            get {
                return Get_Vis(SearchControl.CheckBox10, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox10 {
            get {
                return Get_Vis(SearchControl.CheckBox10, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox10

        #region wCheckBox11

        private string _wCheckBox11 = "N";
        public string wCheckBox11 {
            get { return _wCheckBox11; }
            set { Set(() => wCheckBox11, ref _wCheckBox11, value); }
        }

        public string wCheckBox11Text {
            get { return Get_Record(SearchControl.CheckBox11).pCheckBox_Text; }
        }

        public string wCheckBox11Content {
            get { return Get_Record(SearchControl.CheckBox11).pCheckBox_Content; }
        }

        public int SeqwCheckBox11 {
            get {
                return Get_Seq(SearchControl.CheckBox11);
            }
        }

        public Visibility NViswCheckBox11 {
            get {
                return Get_Vis(SearchControl.CheckBox11, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox11 {
            get {
                return Get_Vis(SearchControl.CheckBox11, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox11

        #region wCheckBox12

        private string _wCheckBox12 = "N";
        public string wCheckBox12 {
            get { return _wCheckBox12; }
            set { Set(() => wCheckBox12, ref _wCheckBox12, value); }
        }

        public string wCheckBox12Text {
            get { return Get_Record(SearchControl.CheckBox12).pCheckBox_Text; }
        }

        public string wCheckBox12Content {
            get { return Get_Record(SearchControl.CheckBox12).pCheckBox_Content; }
        }

        public int SeqwCheckBox12 {
            get {
                return Get_Seq(SearchControl.CheckBox12);
            }
        }

        public Visibility NViswCheckBox12 {
            get {
                return Get_Vis(SearchControl.CheckBox12, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox12 {
            get {
                return Get_Vis(SearchControl.CheckBox12, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox12

        #region wCheckBox13

        private string _wCheckBox13 = "N";
        public string wCheckBox13 {
            get { return _wCheckBox13; }
            set { Set(() => wCheckBox13, ref _wCheckBox13, value); }
        }

        public string wCheckBox13Text {
            get { return Get_Record(SearchControl.CheckBox13).pCheckBox_Text; }
        }

        public string wCheckBox13Content {
            get { return Get_Record(SearchControl.CheckBox13).pCheckBox_Content; }
        }

        public int SeqwCheckBox13 {
            get {
                return Get_Seq(SearchControl.CheckBox13);
            }
        }

        public Visibility NViswCheckBox13 {
            get {
                return Get_Vis(SearchControl.CheckBox13, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox13 {
            get {
                return Get_Vis(SearchControl.CheckBox13, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox13

        #region wCheckBox14

        private string _wCheckBox14 = "N";
        public string wCheckBox14 {
            get { return _wCheckBox14; }
            set { Set(() => wCheckBox14, ref _wCheckBox14, value); }
        }

        public string wCheckBox14Text {
            get { return Get_Record(SearchControl.CheckBox14).pCheckBox_Text; }
        }

        public string wCheckBox14Content {
            get { return Get_Record(SearchControl.CheckBox14).pCheckBox_Content; }
        }

        public int SeqwCheckBox14 {
            get {
                return Get_Seq(SearchControl.CheckBox14);
            }
        }

        public Visibility NViswCheckBox14 {
            get {
                return Get_Vis(SearchControl.CheckBox14, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox14 {
            get {
                return Get_Vis(SearchControl.CheckBox14, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox14

        #region wCheckBox15

        private string _wCheckBox15 = "N";
        public string wCheckBox15 {
            get { return _wCheckBox15; }
            set { Set(() => wCheckBox15, ref _wCheckBox15, value); }
        }

        public string wCheckBox15Text {
            get { return Get_Record(SearchControl.CheckBox15).pCheckBox_Text; }
        }

        public string wCheckBox15Content {
            get { return Get_Record(SearchControl.CheckBox15).pCheckBox_Content; }
        }

        public int SeqwCheckBox15 {
            get {
                return Get_Seq(SearchControl.CheckBox15);
            }
        }

        public Visibility NViswCheckBox15 {
            get {
                return Get_Vis(SearchControl.CheckBox15, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox15 {
            get {
                return Get_Vis(SearchControl.CheckBox15, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox15

        #region wCheckBox16

        private string _wCheckBox16 = "N";
        public string wCheckBox16 {
            get { return _wCheckBox16; }
            set { Set(() => wCheckBox16, ref _wCheckBox16, value); }
        }

        public string wCheckBox16Text {
            get { return Get_Record(SearchControl.CheckBox16).pCheckBox_Text; }
        }

        public string wCheckBox16Content {
            get { return Get_Record(SearchControl.CheckBox16).pCheckBox_Content; }
        }

        public int SeqwCheckBox16 {
            get {
                return Get_Seq(SearchControl.CheckBox16);
            }
        }

        public Visibility NViswCheckBox16 {
            get {
                return Get_Vis(SearchControl.CheckBox16, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox16 {
            get {
                return Get_Vis(SearchControl.CheckBox16, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox16

        #region wCheckBox17

        private string _wCheckBox17 = "N";
        public string wCheckBox17 {
            get { return _wCheckBox17; }
            set { Set(() => wCheckBox17, ref _wCheckBox17, value); }
        }

        public string wCheckBox17Text {
            get { return Get_Record(SearchControl.CheckBox17).pCheckBox_Text; }
        }

        public string wCheckBox17Content {
            get { return Get_Record(SearchControl.CheckBox17).pCheckBox_Content; }
        }

        public int SeqwCheckBox17 {
            get {
                return Get_Seq(SearchControl.CheckBox17);
            }
        }

        public Visibility NViswCheckBox17 {
            get {
                return Get_Vis(SearchControl.CheckBox17, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox17 {
            get {
                return Get_Vis(SearchControl.CheckBox17, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox17

        #region wCheckBox18

        private string _wCheckBox18 = "N";
        public string wCheckBox18 {
            get { return _wCheckBox18; }
            set { Set(() => wCheckBox18, ref _wCheckBox18, value); }
        }

        public string wCheckBox18Text {
            get { return Get_Record(SearchControl.CheckBox18).pCheckBox_Text; }
        }

        public string wCheckBox18Content {
            get { return Get_Record(SearchControl.CheckBox18).pCheckBox_Content; }
        }

        public int SeqwCheckBox18 {
            get {
                return Get_Seq(SearchControl.CheckBox18);
            }
        }

        public Visibility NViswCheckBox18 {
            get {
                return Get_Vis(SearchControl.CheckBox18, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox18 {
            get {
                return Get_Vis(SearchControl.CheckBox18, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox18

        #region wCheckBox19

        private string _wCheckBox19 = "N";
        public string wCheckBox19 {
            get { return _wCheckBox19; }
            set { Set(() => wCheckBox19, ref _wCheckBox19, value); }
        }

        public string wCheckBox19Text {
            get { return Get_Record(SearchControl.CheckBox19).pCheckBox_Text; }
        }

        public string wCheckBox19Content {
            get { return Get_Record(SearchControl.CheckBox19).pCheckBox_Content; }
        }

        public int SeqwCheckBox19 {
            get {
                return Get_Seq(SearchControl.CheckBox19);
            }
        }

        public Visibility NViswCheckBox19 {
            get {
                return Get_Vis(SearchControl.CheckBox19, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox19 {
            get {
                return Get_Vis(SearchControl.CheckBox19, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox19

        #region wCheckBox20

        private string _wCheckBox20 = "N";
        public string wCheckBox20 {
            get { return _wCheckBox20; }
            set { Set(() => wCheckBox20, ref _wCheckBox20, value); }
        }

        public string wCheckBox20Text {
            get { return Get_Record(SearchControl.CheckBox20).pCheckBox_Text; }
        }

        public string wCheckBox20Content {
            get { return Get_Record(SearchControl.CheckBox20).pCheckBox_Content; }
        }

        public int SeqwCheckBox20 {
            get {
                return Get_Seq(SearchControl.CheckBox20);
            }
        }

        public Visibility NViswCheckBox20 {
            get {
                return Get_Vis(SearchControl.CheckBox20, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox20 {
            get {
                return Get_Vis(SearchControl.CheckBox20, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox20

        #region wCheckBox21

        private string _wCheckBox21 = "N";
        public string wCheckBox21 {
            get { return _wCheckBox21; }
            set { Set(() => wCheckBox21, ref _wCheckBox21, value); }
        }

        public string wCheckBox21Text {
            get { return Get_Record(SearchControl.CheckBox21).pCheckBox_Text; }
        }

        public string wCheckBox21Content {
            get { return Get_Record(SearchControl.CheckBox21).pCheckBox_Content; }
        }

        public int SeqwCheckBox21 {
            get {
                return Get_Seq(SearchControl.CheckBox21);
            }
        }

        public Visibility NViswCheckBox21 {
            get {
                return Get_Vis(SearchControl.CheckBox21, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox21 {
            get {
                return Get_Vis(SearchControl.CheckBox21, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox21

        #region wCheckBox22

        private string _wCheckBox22 = "N";
        public string wCheckBox22 {
            get { return _wCheckBox22; }
            set { Set(() => wCheckBox22, ref _wCheckBox22, value); }
        }

        public string wCheckBox22Text {
            get { return Get_Record(SearchControl.CheckBox22).pCheckBox_Text; }
        }

        public string wCheckBox22Content {
            get { return Get_Record(SearchControl.CheckBox22).pCheckBox_Content; }
        }

        public int SeqwCheckBox22 {
            get {
                return Get_Seq(SearchControl.CheckBox22);
            }
        }

        public Visibility NViswCheckBox22 {
            get {
                return Get_Vis(SearchControl.CheckBox22, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox22 {
            get {
                return Get_Vis(SearchControl.CheckBox22, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox22

        #region wCheckBox23

        private string _wCheckBox23 = "N";
        public string wCheckBox23 {
            get { return _wCheckBox23; }
            set { Set(() => wCheckBox23, ref _wCheckBox23, value); }
        }

        public string wCheckBox23Text {
            get { return Get_Record(SearchControl.CheckBox23).pCheckBox_Text; }
        }

        public string wCheckBox23Content {
            get { return Get_Record(SearchControl.CheckBox23).pCheckBox_Content; }
        }

        public int SeqwCheckBox23 {
            get {
                return Get_Seq(SearchControl.CheckBox23);
            }
        }

        public Visibility NViswCheckBox23 {
            get {
                return Get_Vis(SearchControl.CheckBox23, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox23 {
            get {
                return Get_Vis(SearchControl.CheckBox23, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox23

        #region wCheckBox24

        private string _wCheckBox24 = "N";
        public string wCheckBox24 {
            get { return _wCheckBox24; }
            set { Set(() => wCheckBox24, ref _wCheckBox24, value); }
        }

        public string wCheckBox24Text {
            get { return Get_Record(SearchControl.CheckBox24).pCheckBox_Text; }
        }

        public string wCheckBox24Content {
            get { return Get_Record(SearchControl.CheckBox24).pCheckBox_Content; }
        }

        public int SeqwCheckBox24 {
            get {
                return Get_Seq(SearchControl.CheckBox24);
            }
        }

        public Visibility NViswCheckBox24 {
            get {
                return Get_Vis(SearchControl.CheckBox24, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox24 {
            get {
                return Get_Vis(SearchControl.CheckBox24, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox24

        #region wCheckBox25

        private string _wCheckBox25 = "N";
        public string wCheckBox25 {
            get { return _wCheckBox25; }
            set { Set(() => wCheckBox25, ref _wCheckBox25, value); }
        }

        public string wCheckBox25Text {
            get { return Get_Record(SearchControl.CheckBox25).pCheckBox_Text; }
        }

        public string wCheckBox25Content {
            get { return Get_Record(SearchControl.CheckBox25).pCheckBox_Content; }
        }

        public int SeqwCheckBox25 {
            get {
                return Get_Seq(SearchControl.CheckBox25);
            }
        }

        public Visibility NViswCheckBox25 {
            get {
                return Get_Vis(SearchControl.CheckBox25, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox25 {
            get {
                return Get_Vis(SearchControl.CheckBox25, ParentPanel.AdvPanel);
            }
        }

        #endregion wCheckBox25

        #region UcIntRange
        public int SeqUcIntRange {
            get {
                return Get_Seq(SearchControl.UcIntRange);
            }
        }

        public Visibility NVisUcIntRange {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM;

        public UserControls.UcIntRangeViewModel UcIntRangeVM {
            get {
                //Load when using control
                if (_UcIntRangeVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange).Any()) {
                    _UcIntRangeVM = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM.IntRangeText = Get_Record(SearchControl.UcIntRange).pUcIntRange_Text;
                }
                return _UcIntRangeVM;
            }
        }
        #endregion

        #region UcIntRange2
        public int SeqUcIntRange2 {
            get {
                return Get_Seq(SearchControl.UcIntRange2);
            }
        }

        public Visibility NVisUcIntRange2 {
            get {
                return Get_Vis(SearchControl.UcIntRange2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange2 {
            get {
                return Get_Vis(SearchControl.UcIntRange2, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM2;

        public UserControls.UcIntRangeViewModel UcIntRangeVM2 {
            get {
                //Load when using control
                if (_UcIntRangeVM2 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange2).Any()) {
                    _UcIntRangeVM2 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM2.IntRangeText = Get_Record(SearchControl.UcIntRange2).pUcIntRange_Text;
                }
                return _UcIntRangeVM2;
            }
        }
        #endregion

        #region UcIntRange3
        public int SeqUcIntRange3 {
            get {
                return Get_Seq(SearchControl.UcIntRange3);
            }
        }

        public Visibility NVisUcIntRange3 {
            get {
                return Get_Vis(SearchControl.UcIntRange3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange3 {
            get {
                return Get_Vis(SearchControl.UcIntRange3, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM3;

        public UserControls.UcIntRangeViewModel UcIntRangeVM3 {
            get {
                //Load when using control
                if (_UcIntRangeVM3 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange3).Any()) {
                    _UcIntRangeVM3 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM3.IntRangeText = Get_Record(SearchControl.UcIntRange3).pUcIntRange_Text;
                }
                return _UcIntRangeVM3;
            }
        }
        #endregion

        #region UcIntRange4
        public int SeqUcIntRange4 {
            get {
                return Get_Seq(SearchControl.UcIntRange4);
            }
        }

        public Visibility NVisUcIntRange4 {
            get {
                return Get_Vis(SearchControl.UcIntRange4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange4 {
            get {
                return Get_Vis(SearchControl.UcIntRange4, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM4;

        public UserControls.UcIntRangeViewModel UcIntRangeVM4 {
            get {
                //Load when using control
                if (_UcIntRangeVM4 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange4).Any()) {
                    _UcIntRangeVM4 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM4.IntRangeText = Get_Record(SearchControl.UcIntRange4).pUcIntRange_Text;
                }
                return _UcIntRangeVM4;
            }
        }
        #endregion

        #region UcIntRange5
        public int SeqUcIntRange5 {
            get {
                return Get_Seq(SearchControl.UcIntRange5);
            }
        }

        public Visibility NVisUcIntRange5 {
            get {
                return Get_Vis(SearchControl.UcIntRange5, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange5 {
            get {
                return Get_Vis(SearchControl.UcIntRange5, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM5;

        public UserControls.UcIntRangeViewModel UcIntRangeVM5 {
            get {
                //Load when using control
                if (_UcIntRangeVM5 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange5).Any()) {
                    _UcIntRangeVM5 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM5.IntRangeText = Get_Record(SearchControl.UcIntRange5).pUcIntRange_Text;
                }
                return _UcIntRangeVM5;
            }
        }
        #endregion

        #region UcIntRange6
        public int SeqUcIntRange6 {
            get {
                return Get_Seq(SearchControl.UcIntRange6);
            }
        }

        public Visibility NVisUcIntRange6 {
            get {
                return Get_Vis(SearchControl.UcIntRange6, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange6 {
            get {
                return Get_Vis(SearchControl.UcIntRange6, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM6;

        public UserControls.UcIntRangeViewModel UcIntRangeVM6 {
            get {
                //Load when using control
                if (_UcIntRangeVM6 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange6).Any()) {
                    _UcIntRangeVM6 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM6.IntRangeText = Get_Record(SearchControl.UcIntRange6).pUcIntRange_Text;
                }
                return _UcIntRangeVM6;
            }
        }
        #endregion

        #region UcIntRange7
        public int SeqUcIntRange7 {
            get {
                return Get_Seq(SearchControl.UcIntRange7);
            }
        }

        public Visibility NVisUcIntRange7 {
            get {
                return Get_Vis(SearchControl.UcIntRange7, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange7 {
            get {
                return Get_Vis(SearchControl.UcIntRange7, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM7;

        public UserControls.UcIntRangeViewModel UcIntRangeVM7 {
            get {
                //Load when using control
                if (_UcIntRangeVM7 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange7).Any()) {
                    _UcIntRangeVM7 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM7.IntRangeText = Get_Record(SearchControl.UcIntRange7).pUcIntRange_Text;
                }
                return _UcIntRangeVM7;
            }
        }
        #endregion

        #region UcIntRange8
        public int SeqUcIntRange8 {
            get {
                return Get_Seq(SearchControl.UcIntRange8);
            }
        }

        public Visibility NVisUcIntRange8 {
            get {
                return Get_Vis(SearchControl.UcIntRange8, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange8 {
            get {
                return Get_Vis(SearchControl.UcIntRange8, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM8;

        public UserControls.UcIntRangeViewModel UcIntRangeVM8 {
            get {
                //Load when using control
                if (_UcIntRangeVM8 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange8).Any()) {
                    _UcIntRangeVM8 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM8.IntRangeText = Get_Record(SearchControl.UcIntRange8).pUcIntRange_Text;
                }
                return _UcIntRangeVM8;
            }
        }
        #endregion

        #region UcIntRange9
        public int SeqUcIntRange9 {
            get {
                return Get_Seq(SearchControl.UcIntRange9);
            }
        }

        public Visibility NVisUcIntRange9 {
            get {
                return Get_Vis(SearchControl.UcIntRange9, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange9 {
            get {
                return Get_Vis(SearchControl.UcIntRange9, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM9;

        public UserControls.UcIntRangeViewModel UcIntRangeVM9 {
            get {
                //Load when using control
                if (_UcIntRangeVM9 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange9).Any()) {
                    _UcIntRangeVM9 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM9.IntRangeText = Get_Record(SearchControl.UcIntRange9).pUcIntRange_Text;
                }
                return _UcIntRangeVM9;
            }
        }
        #endregion

        #region UcIntRange10
        public int SeqUcIntRange10 {
            get {
                return Get_Seq(SearchControl.UcIntRange10);
            }
        }

        public Visibility NVisUcIntRange10 {
            get {
                return Get_Vis(SearchControl.UcIntRange10, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange10 {
            get {
                return Get_Vis(SearchControl.UcIntRange10, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM10;

        public UserControls.UcIntRangeViewModel UcIntRangeVM10 {
            get {
                //Load when using control
                if (_UcIntRangeVM10 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange10).Any()) {
                    _UcIntRangeVM10 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM10.IntRangeText = Get_Record(SearchControl.UcIntRange10).pUcIntRange_Text;
                }
                return _UcIntRangeVM10;
            }
        }
        #endregion

        #region UcIntRange11
        public int SeqUcIntRange11 {
            get {
                return Get_Seq(SearchControl.UcIntRange11);
            }
        }

        public Visibility NVisUcIntRange11 {
            get {
                return Get_Vis(SearchControl.UcIntRange11, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange11 {
            get {
                return Get_Vis(SearchControl.UcIntRange11, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM11;

        public UserControls.UcIntRangeViewModel UcIntRangeVM11 {
            get {
                //Load when using control
                if (_UcIntRangeVM11 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange11).Any()) {
                    _UcIntRangeVM11 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM11.IntRangeText = Get_Record(SearchControl.UcIntRange11).pUcIntRange_Text;
                }
                return _UcIntRangeVM11;
            }
        }
        #endregion

        #region UcIntRange12
        public int SeqUcIntRange12 {
            get {
                return Get_Seq(SearchControl.UcIntRange12);
            }
        }

        public Visibility NVisUcIntRange12 {
            get {
                return Get_Vis(SearchControl.UcIntRange12, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange12 {
            get {
                return Get_Vis(SearchControl.UcIntRange12, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM12;

        public UserControls.UcIntRangeViewModel UcIntRangeVM12 {
            get {
                //Load when using control
                if (_UcIntRangeVM12 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange12).Any()) {
                    _UcIntRangeVM12 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM12.IntRangeText = Get_Record(SearchControl.UcIntRange12).pUcIntRange_Text;
                }
                return _UcIntRangeVM12;
            }
        }
        #endregion

        #region UcIntRange13
        public int SeqUcIntRange13 {
            get {
                return Get_Seq(SearchControl.UcIntRange13);
            }
        }

        public Visibility NVisUcIntRange13 {
            get {
                return Get_Vis(SearchControl.UcIntRange13, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange13 {
            get {
                return Get_Vis(SearchControl.UcIntRange13, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcIntRangeViewModel _UcIntRangeVM13;

        public UserControls.UcIntRangeViewModel UcIntRangeVM13 {
            get {
                //Load when using control
                if (_UcIntRangeVM13 == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcIntRange13).Any()) {
                    _UcIntRangeVM13 = new UserControls.UcIntRangeViewModel();

                    _UcIntRangeVM13.IntRangeText = Get_Record(SearchControl.UcIntRange13).pUcIntRange_Text;
                }
                return _UcIntRangeVM13;
            }
        }
        #endregion

        //#region RadioGrp1
        //public int SeqwRadioGrp1 {
        //    get {
        //        return Get_Seq(SearchControl.RadioGrp1);
        //    }
        //}

        //public Visibility NViswRadioGrp1 {
        //    get {
        //        return Get_Vis(SearchControl.RadioGrp1, ParentPanel.NormalPanel);
        //    }
        //}

        //public Visibility AViswRadioGrp1 {
        //    get {
        //        return Get_Vis(SearchControl.RadioGrp1, ParentPanel.AdvPanel);
        //    }
        //}

        //public string wRadioGrp1Text {
        //    get { return Get_Record(SearchControl.RadioGrp1).pRadioGrp_Text; }
        //}



        //public List<RadioButtonControl> RadioButtonLst1 {
        //    get {
        //        return Get_Record(SearchControl.RadioGrp1).pRadioButtonControlsSource;
        //    }
        //}
        //#endregion
        #region UcCustomer

        public string wUcCustomerText {
            get { return Get_Record(SearchControl.UcCustomer).pText_Text; }
        }

        public int SeqUcCustomer {
            get {
                return Get_Seq(SearchControl.UcCustomer);
            }
        }

        public Visibility NVisCustomer {
            get {
                return Get_Vis(SearchControl.UcCustomer, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisCustomer {
            get {
                return Get_Vis(SearchControl.UcCustomer, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcCustomerViewModel _UcCustomerVM;

        public UserControls.UcCustomerViewModel UcCustomerVM {
            get {
                //Load when using control
                if (_UcCustomerVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcCustomer).Any()) {
                    _UcCustomerVM = new UserControls.UcCustomerViewModel();
                }
                return _UcCustomerVM;
            }
        }
        #endregion

        #region UcCustomerID

        public int SeqUcCustomerID {
            get {
                return Get_Seq(SearchControl.UcCustomerID);
            }
        }

        public Visibility NVisCustomerID {
            get {
                return Get_Vis(SearchControl.UcCustomerID, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisCustomerID {
            get {
                return Get_Vis(SearchControl.UcCustomerID, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcCustomerIDViewModel _UcCustomerIDVM;

        public UserControls.UcCustomerIDViewModel UcCustomerIDVM {
            get {
                //Load when using control
                if (_UcCustomerIDVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcCustomerID).Any()) {
                    _UcCustomerIDVM = new UserControls.UcCustomerIDViewModel();
                }
                return _UcCustomerIDVM;
            }
        }
        #endregion

        #region UcDepartment
        public int SeqUcDepartment {
            get {
                return Get_Seq(SearchControl.UcDepartment);
            }
        }

        public Visibility NVisDepartment {
            get {
                return Get_Vis(SearchControl.UcDepartment, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisDepartment {
            get {
                return Get_Vis(SearchControl.UcDepartment, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcDepartmentViewModel _UcDepartmentVM;

        public UserControls.UcDepartmentViewModel UcDepartmentVM {
            get {
                //Load when using control
                if (_UcDepartmentVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcDepartment).Any()) {
                    _UcDepartmentVM = new UserControls.UcDepartmentViewModel();
                }
                return _UcDepartmentVM;
            }
        }

        #endregion

        #region UcPhotoUpload
        public int SeqUcPhotoUpload {
            get {
                return Get_Seq(SearchControl.UcPhotoUpload);
            }
        }

        public Visibility NVisPhotoUpload {
            get {
                return Get_Vis(SearchControl.UcPhotoUpload, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisPhotoUpload {
            get {
                return Get_Vis(SearchControl.UcPhotoUpload, ParentPanel.AdvPanel);
            }
        }

        private UserControls.UcPhotoUploadViewModel _UcPhotoUploadVM;

        public UserControls.UcPhotoUploadViewModel UcPhotoUploadVM {
            get {
                //Load when using control
                if (_UcPhotoUploadVM == null && SearchPanelModel.Where(q => q.pControl == SearchControl.UcPhotoUpload).Any()) {
                    _UcPhotoUploadVM = new UserControls.UcPhotoUploadViewModel();
                    _UcPhotoUploadVM.wTitle = Get_Record(SearchControl.UcPhotoUpload).pUcPhotoUploadVM_Title;
                }
                return _UcPhotoUploadVM;
            }
        }

        #endregion

        #region AutoCompleteTextBox1
        public Visibility AViswAutoCompleteTB1 {
            get { return Get_Vis(SearchControl.AutoCompleteTextBox1, ParentPanel.AdvPanel); }
        }
        public Visibility AViswAutoCompleteTB2 {
            get { return Get_Vis(SearchControl.AutoCompleteTextBox2, ParentPanel.AdvPanel); }
        }
        public Visibility AViswAutoCompleteTB3 {
            get { return Get_Vis(SearchControl.AutoCompleteTextBox3, ParentPanel.AdvPanel); }
        }

        public Visibility NViswAutoCompleteTB1 {
            get { return Get_Vis(SearchControl.AutoCompleteTextBox1, ParentPanel.NormalPanel); }
        }

        public Visibility NViswAutoCompleteTB2 {
            get { return Get_Vis(SearchControl.AutoCompleteTextBox2, ParentPanel.NormalPanel); }
        }
        public Visibility NViswAutoCompleteTB3 {
            get { return Get_Vis(SearchControl.AutoCompleteTextBox3, ParentPanel.NormalPanel); }
        }

        private Option __selectedAutoCompleteTB1;
        public Option SelectedAutoCompleteTB1 {
            get { return __selectedAutoCompleteTB1; }
            set { Set(() => SelectedAutoCompleteTB1, ref __selectedAutoCompleteTB1, value); }
        }

        private Option __selectedAutoCompleteTB2;
        public Option SelectedAutoCompleteTB2 {
            get { return __selectedAutoCompleteTB2; }
            set { Set(() => SelectedAutoCompleteTB2, ref __selectedAutoCompleteTB2, value); }
        }
        private Option __selectedAutoCompleteTB3;
        public Option SelectedAutoCompleteTB3 {
            get { return __selectedAutoCompleteTB3; }
            set { Set(() => SelectedAutoCompleteTB3, ref __selectedAutoCompleteTB3, value); }
        }


        public string wAutoCompleteTB1 {
            get { return Get_Record(SearchControl.AutoCompleteTextBox1).pAutoComplete_Text; }
        }
        public string wAutoCompleteTB2 {
            get { return Get_Record(SearchControl.AutoCompleteTextBox2).pAutoComplete_Text; }
        }
        public string wAutoCompleteTB3 {
            get { return Get_Record(SearchControl.AutoCompleteTextBox3).pAutoComplete_Text; }
        }


        private AutoCompleteProvider _autoCompleteProvider1;
        public AutoCompleteProvider AutoCompleteProvider1 {
            get {
                var _pProvider = Get_Record(SearchControl.AutoCompleteTextBox1).pAutoCompleteProvider;
                return _autoCompleteProvider1 = new AutoCompleteProvider(_pProvider);
            }
        }

        private AutoCompleteProvider _autoCompleteProvider2;
        public AutoCompleteProvider AutoCompleteProvider2 {
            get {
                var _pProvider = Get_Record(SearchControl.AutoCompleteTextBox2).pAutoCompleteProvider;
                return _autoCompleteProvider2 = new AutoCompleteProvider(_pProvider);
            }
        }

        private AutoCompleteProvider _autoCompleteProvider3;
        public AutoCompleteProvider AutoCompleteProvider3 {
            get {
                var _pProvider = Get_Record(SearchControl.AutoCompleteTextBox3).pAutoCompleteProvider;
                return _autoCompleteProvider3 = new AutoCompleteProvider(_pProvider);
            }
        }

        public int SeqwAutoCompleteTB1 {
            get { return Get_Seq(SearchControl.AutoCompleteTextBox1); }
        }
        public int SeqwAutoCompleteTB2 {
            get { return Get_Seq(SearchControl.AutoCompleteTextBox2); }
        }

        public int SeqwAutoCompleteTB3 {
            get { return Get_Seq(SearchControl.AutoCompleteTextBox3); }
        }

        #endregion

        public void Reset() {
            Set_VisSearchPanel(Visibility.Visible);
            wLocation = "";
            if (_UcCompanyVM != null) {
                _UcCompanyVM.Reset();
            }
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
            }
            if (_UcAgentCodeVM2 != null) {
                _UcAgentCodeVM2.Reset();
            }

            if (_UcStaffVM != null) {
                _UcStaffVM.Reset();
            }

            if (_UcDateVM != null) {
                _UcDateVM.Reset();
            }

            if (_UcDate2VM != null) {
                _UcDate2VM.Reset();
            }

            if (_UcDate3VM != null) {
                _UcDate3VM.Reset();
            }

            if (_UcDate4VM != null) {
                _UcDate4VM.Reset();
            }

            if (_UcDateTimePeriodVM != null) {
                _UcDateTimePeriodVM.Reset();
            }
            if (UcDateTimePeriod2VM != null) {
                UcDateTimePeriod2VM.Reset();
            }
            if (UcDateTimePeriod3VM != null) {
                UcDateTimePeriod3VM.Reset();
            }
            if (UcDateTimePeriod4VM != null) {
                UcDateTimePeriod4VM.Reset();
            }
            if (_UcRoleVM != null) {
            }

            if (_UcList1VM != null) {
                _UcList1VM.Reset();
            }
            if (_UcList2VM != null) {
                _UcList2VM.Reset();
            }
            if (_UcList3VM != null) {
                _UcList3VM.Reset();
            }
            if (_UcList4VM != null) {
                _UcList4VM.Reset();
            }
            if (_UcList5VM != null) {
                _UcList5VM.Reset();
            }
            if (_UcList6VM != null) {
                _UcList6VM.Reset();
            }
            if (_UcList7VM != null) {
                _UcList7VM.Reset();
            }
            if (_UcList8VM != null) {
                _UcList8VM.Reset();
            }
            if (_UcList9VM != null) {
                _UcList9VM.Reset();
            }
            if (_UcList10VM != null) {
                _UcList10VM.Reset();
            }
            if (_UcList11VM != null) {
                _UcList11VM.Reset();
            }
            if (_UcList12VM != null) {
                _UcList12VM.Reset();
            }
            if (_UcList13VM != null) {
                _UcList13VM.Reset();
            }
            if (_UcList14VM != null) {
                _UcList14VM.Reset();
            }
            if (_UcList15VM != null) {
                _UcList15VM.Reset();
            }
            if (_UcList16VM != null) {
                _UcList16VM.Reset();
            }
            if (_UcList17VM != null) {
                _UcList17VM.Reset();
            }
            if (_UcList18VM != null) {
                _UcList18VM.Reset();
            }
            if (_UcList19VM != null) {
                _UcList19VM.Reset();
            }
            if (_UcList20VM != null) {
                _UcList20VM.Reset();
            }

            if (_UcDateShiftVM != null) {
                _UcDateShiftVM.Reset();
            }

            if (_UcAgentListVM != null) {
                _UcAgentListVM.Reset();
            }

            if (_UcCustomerVM != null) {
                _UcCustomerVM.Reset();

            }
            if (_UcCustomerIDVM != null) {
                _UcCustomerIDVM.Reset();
            }

            if (_UcDepartmentVM != null) {
                _UcDepartmentVM.Reset();
            }

            wCurrCode = "";
            wToCurrCode = "";

            wText1 = string.Empty;
            wText2 = string.Empty;
            wText3 = string.Empty;
            wText4 = string.Empty;
            wText5 = string.Empty;
            wText7 = string.Empty;

            wCheckBox1 = "N";
            wCheckBox2 = "N";
            wCheckBox3 = "N";
            wCheckBox4 = "N";
            wCheckBox5 = "N";
            wCheckBox6 = "N";
            wCheckBox7 = "N";
            wCheckBox8 = "N";
            wCheckBox9 = "N";
            wCheckBox10 = "N";
            wCheckBox11 = "N";
            wCheckBox12 = "N";
            wCheckBox13 = "N";
            wCheckBox14 = "N";
            wCheckBox15 = "N";
            wCheckBox16 = "N";
            wCheckBox17 = "N";
            wCheckBox18 = "N";
            wCheckBox19 = "N";
            wCheckBox20 = "N";
            wCheckBox21 = "N";
            wCheckBox22 = "N";
            wCheckBox23 = "N";
            wCheckBox24 = "N";
            wCheckBox25 = "N";

            if (_UcIntRangeVM != null) {
                _UcIntRangeVM.Reset();
            }
            if (_UcIntRangeVM2 != null) {
                _UcIntRangeVM2.Reset();
            }
            if (_UcIntRangeVM3 != null) {
                _UcIntRangeVM3.Reset();
            }
            if (_UcIntRangeVM4 != null) {
                _UcIntRangeVM4.Reset();
            }
            if (_UcIntRangeVM5 != null) {
                _UcIntRangeVM5.Reset();
            }
            if (_UcIntRangeVM6 != null) {
                _UcIntRangeVM6.Reset();
            }
            if (_UcIntRangeVM7 != null) {
                _UcIntRangeVM7.Reset();
            }
            if (_UcIntRangeVM8 != null) {
                _UcIntRangeVM8.Reset();
            }
            if (_UcIntRangeVM9 != null) {
                _UcIntRangeVM9.Reset();
            }
            if (_UcIntRangeVM10 != null) {
                _UcIntRangeVM10.Reset();
            }
            if (_UcIntRangeVM11 != null) {
                _UcIntRangeVM11.Reset();
            }
            if (_UcIntRangeVM12 != null) {
                _UcIntRangeVM12.Reset();
            }
            if (_UcIntRangeVM13 != null) {
                _UcIntRangeVM13.Reset();
            }
            if (SelectedAutoCompleteTB1 != null) {
                SelectedAutoCompleteTB1 = new Option { Title = string.Empty, Key = "0" };
            }
            if (SelectedAutoCompleteTB2 != null) {
                SelectedAutoCompleteTB2 = new Option { Title = string.Empty, Key = "0" };
            }
            if (SelectedAutoCompleteTB3 != null) {
                SelectedAutoCompleteTB3 = new Option { Title = string.Empty, Key = "0" };
            }
        }

        //------------------------------------------------------------------------

    }
}