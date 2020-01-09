using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.CRM.Utils;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using RollsMary.VIP.View;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    public sealed class PersonLstViewModel : MvvmObserver {
        private readonly IVIPRepository __repository;
        // 備份，用來保存前對比哪個VIP客戶【是否送禮】修改過，沒有修改過的用戶不保存
        private GetVIPPersonLstResult[] __oldVIPPersonLst;

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private bool __isAllPresentGift;
        public bool IsAllPresentGift {
            get { return __isAllPresentGift; }
            set { this.SetValue(ref __isAllPresentGift, value); }
        }


        private bool __exportAllVIPPerson;
        public bool ExportAllVIPPerson {
            get { return __exportAllVIPPerson; }
            set { this.SetValue(ref __exportAllVIPPerson, value); }
        }

        private ObservableCollection<GetVIPPersonLstResult> __vipPersonLst;
        public ObservableCollection<GetVIPPersonLstResult> VIPPersonLst {
            get { return __vipPersonLst ?? (__vipPersonLst = new ObservableCollection<GetVIPPersonLstResult>()); }
        }

        private ReadOnlyCollection<Option> __authIdentityLst;
        public ReadOnlyCollection<Option> AuthIdentityLst {
            get { return __authIdentityLst; }
            set { this.SetValue(ref __authIdentityLst, value); }
        }

        private ReadOnlyCollection<Option> __personIdentityLst;
        public ReadOnlyCollection<Option> PersonIdentityLst {
            get { return __personIdentityLst; }
            set { this.SetValue(ref __personIdentityLst, value); }
        }

        private ReadOnlyCollection<Option> __relationshipLst;
        public ReadOnlyCollection<Option> RelationshipLst {
            get { return __relationshipLst; }
            set { this.SetValue(ref __relationshipLst, value); }
        }

        private ReadOnlyCollection<Option> __genderLst;
        public ReadOnlyCollection<Option> GenderLst {
            get { return __genderLst; }
            set { this.SetValue(ref __genderLst, value); }
        }

        private ReadOnlyCollection<Option> __calendarTypeLst;
        public ReadOnlyCollection<Option> CalendarTypeLst {
            get { return __calendarTypeLst; }
            set { this.SetValue(ref __calendarTypeLst, value); }
        }

        private ReadOnlyCollection<Option> __contactWayLst;
        public ReadOnlyCollection<Option> ContactWayLst {
            get { return __contactWayLst; }
            set { this.SetValue(ref __contactWayLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editPersonCommand;
        public ICommand EditPersonCommand {
            get { return __editPersonCommand ?? (__editPersonCommand = new RelayCommand<GetVIPPersonLstResult>(EditPerson)); }
        }

        private ICommand __savePersonCommand;
        public ICommand SavePersonCommand {
            get { return __savePersonCommand ?? (__savePersonCommand = new RelayCommand(Save)); }
        }
        #endregion

        public void SetPresentGift() {
            this.IsAllPresentGift = this.VIPPersonLst.All(item => item.wIsPresentGift == 'Y');
        }

        public void SetAllPresentGift() {
            this.VIPPersonLst.Foreach(item => item.wIsPresentGift = this.IsAllPresentGift ? 'Y' : 'N');
        }

        #region CONSTRUCTOR
        public PersonLstViewModel() {
            __repository = new VIPRepository();
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VIPPERSONLST;
            ModuleTitle = ViewModelCode.VIPPERSONLST;
            TitleName = Lang.typeVIPPERSONLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.Set_CommandEnable(CommandLst.SaveCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;
            await this.LoadSearchPanelData();
            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.VIPPERSONDTL };
            CreatePopup(typeof(PersonDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void Run_ResetCommand() {
            this.SearchPanelVM.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override bool Before_SaveCommand() {
            var _lst = this.VIPPersonLst.Where(item => item.wIsPresentGift != this.__oldVIPPersonLst?.FirstOrDefault(x => x.RowID == item.RowID)?.wIsPresentGift).ToArray();

            if (_lst.Any(item => !(item.wYear > 1 && item.wMonth > 0 && item.wDay > 0))) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtBirthday));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (this.VIPPersonLst.Count > 0) {
                this.SavePersonBirthday();
            }
        }

        public override void Run_ExportCommand() {
            this.ExportAllVIPPerson = true;
        }

        public override async void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetVIPPersonLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == this.FunctionCd && pActionType == "UPDATE") {
                Run_SaveCommand();
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region Load Search Panel Data
        private async Task LoadSearchPanelData() {
            try {
                ReadOnlyCollection<Option> _genderLst = null;
                ReadOnlyCollection<Option> _authIdentityLst = null;
                ReadOnlyCollection<Option> _personIdentityLst = null;
                ReadOnlyCollection<Option> _calendarTypeLst = null;
                ReadOnlyCollection<Option> _relationshipLst = null;
                ReadOnlyCollection<Option> _contactWayLst = null;
                ReadOnlyCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500),
                        () => _genderLst = OptionLst.LoadGender(false, false),
                        () => _authIdentityLst = OptionLst.LoadAuthIdentity(true),
                        () => _personIdentityLst = OptionLst.LoadPersonIdentity(true),
                        () => _calendarTypeLst = OptionLst.LoadCalendarType(true),
                        () => _relationshipLst = OptionLst.LoadRelationship(false),
                        () => _contactWayLst = OptionLst.LoadContactWay(true),
                        () => _statusLst = OptionLst.LoadCommonStatus(true));
                });

                this.GenderLst = _genderLst;
                this.AuthIdentityLst = _authIdentityLst;
                this.PersonIdentityLst = _personIdentityLst;
                this.CalendarTypeLst = _calendarTypeLst;
                this.RelationshipLst = _relationshipLst;
                this.ContactWayLst = _contactWayLst;

                this.SearchPanelVM = this.GetSearchPanelVM(_statusLst);
                this.SearchPanelVM.ShowShortSearchPanel();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private SearchPanelViewModel GetSearchPanelVM(IEnumerable<Option> statusLst) {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pAgentCode",
                pControl = SearchControl.Text1,
                pSeq = 1,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pText_Text = Lang.txtAgentCodeInTitle
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pPersonName",
                pControl = SearchControl.Text2,
                pSeq = 2,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pText_Text = Lang.txtVIPPersonName
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pPersonIdentity",
                pControl = SearchControl.UcList1,
                pSeq = 3,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = PersonIdentityLst.ToList(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox,
                pUcList_ItemListName = Lang.txtVIPPersonIdentity
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pAuthIdentity",
                pControl = SearchControl.UcList2,
                pSeq = 4,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = AuthIdentityLst.ToList(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox,
                pUcList_ItemListName = Lang.txtAgentAuthIdentity
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pVIPPersonStatus",
                pControl = SearchControl.UcList3,
                pSeq = 5,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = statusLst.ToList(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox,
                pUcList_ItemListName = Lang.wStatus
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pIsPresentGift",
                pControl = SearchControl.UcList4,
                pSeq = 6,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = OptionLst.LoadYNLst(true).ToList(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox,
                pUcList_ItemListName = Lang.txtPresentGift
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pCalendarType",
                pControl = SearchControl.UcList5,
                pSeq = 7,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = CalendarTypeLst.ToList(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox,
                pUcList_ItemListName = Lang.txtCalendarType
            });

            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pName = "pBirthdayMonth",
                pControl = SearchControl.Text3,
                pSeq = 8,
                pVisibility = true,
                pParentPanel = ParentPanel.NormalPanel,
                pText_Text = Lang.txtBirthdayMonth
            });

            return _spvm;
        }
        #endregion

        #region Load VIP Person
        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var _lst = this.LoadDataCallback(_rp);
                if (_lst?.Length > 0) {
                    this.VIPPersonLst.Clear();
                    this.VIPPersonLst.AddRange(_lst);
                    this.UcPagerVM.RecordCount = _lst[0].wRecordCount.GetValueOrDefault(0);

                    this.SearchPanelVM.ShowShortSearchPanel();
                } else {
                    this.VIPPersonLst.Clear();
                    this.UcPagerVM.RecordCount = 0;
                }

                this.SetPresentGift();
                this.__oldVIPPersonLst = this.VIPPersonLst.Select(item => new GetVIPPersonLstResult { RowID = item.RowID, wIsPresentGift = item.wIsPresentGift }).ToArray();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetVIPPersonLstRp LoadData(int pageNum, int pageSize) {
            string _filterXML = this.GetFilter();

            var _rt = new GetVIPPersonLstRt {
                pXMLFilter = _filterXML,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetVIPPersonLst(_rt);
        }

        private GetVIPPersonLstResult[] LoadDataCallback(GetVIPPersonLstRp _rp) {
            GetVIPPersonLstResult[] _lst = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;
                    _lst.Foreach(item => {
                        // 客戶身份、戶口授權人身份
                        item.wPersonIdentityName = this.PersonIdentityLst.FirstOrDefault(x => x.Key == item.wPersonIdentity)?.Title;

                        // 關係
                        if (item.wRelationship != "999")
                            item.wRelationshipName = this.RelationshipLst.FirstOrDefault(x => x.Key == item.wRelationship)?.Title;
                        else
                            item.wRelationshipName = item.wOtherRelationship;

                        // 慶生日期（慶生日期不能為最小日期：0001-01-01）
                        if (item.wYear > 1 && item.wMonth > 0 && item.wDay > 0) {
                            if (item.wCalendarType == "Lunar") {
                                var _solarDt = ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                                if (_solarDt != null)
                                    item.wBirthday = ChineseCalendar.GetLunarYearMonthDay(_solarDt.Value);
                            } else {
                                item.wBirthday = new DateTime(item.wYear, item.wMonth, item.wDay).ToString(ConstantString.STR_DATE);
                            }
                        }
                    });
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }

        private string GetFilter() {
            var _filterLst = new Dictionary<string, string>() {
                { "pDeptFollow", string.Join(",", LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == this.FunctionCd && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")))}
            };
            var _spvm = this.SearchPanelVM;

            foreach (var item in _spvm.SearchPanelModel) {
                switch (item.pControl) {
                    case SearchControl.Text1:
                        if (!string.IsNullOrWhiteSpace(_spvm.wText1))
                            _filterLst.Add(item.pName, _spvm.wText1);
                        break;
                    case SearchControl.Text2:
                        if (!string.IsNullOrWhiteSpace(_spvm.wText2))
                            _filterLst.Add(item.pName, _spvm.wText2);
                        break;
                    case SearchControl.Text3:
                        if (!string.IsNullOrWhiteSpace(_spvm.wText3)) {
                            var _month = 1;

                            if (int.TryParse(_spvm.wText3, out _month) && _month >= 0 && _month <= 12) {
                                _filterLst.Add(item.pName, _month.ToString());
                            } else {
                                _spvm.wText3 = string.Empty;
                            }
                        }
                        break;
                    case SearchControl.UcList1:
                        if (!string.IsNullOrWhiteSpace(_spvm.UcList1VM.Key))
                            _filterLst.Add(item.pName, _spvm.UcList1VM.Key);
                        break;
                    case SearchControl.UcList2:
                        if (!string.IsNullOrWhiteSpace(_spvm.UcList2VM.Key))
                            _filterLst.Add(item.pName, _spvm.UcList2VM.Key);
                        break;
                    case SearchControl.UcList3:
                        if (!string.IsNullOrWhiteSpace(_spvm.UcList3VM.Key))
                            _filterLst.Add(item.pName, _spvm.UcList3VM.Key);
                        break;
                    case SearchControl.UcList4:
                        if (!string.IsNullOrWhiteSpace(_spvm.UcList4VM.Key))
                            _filterLst.Add(item.pName, _spvm.UcList4VM.Key);
                        break;
                    case SearchControl.UcList5:
                        if (!string.IsNullOrWhiteSpace(_spvm.UcList5VM.Key))
                            _filterLst.Add(item.pName, _spvm.UcList5VM.Key);
                        break;
                    default:
                        break;
                }
            }

            return $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void EditPerson(GetVIPPersonLstResult result) {
            var _param = new ModelBase { bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.VIPPERSONDTL };
            CreatePopup(typeof(PersonDtlView), string.Empty, _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        private void Save() {
            if (LoginInfo.RoleFunctionList.FirstOrDefault(x => x.wFunctionCd == FunctionCd && x.wActionType == SysInfo.CommandTypeLst.GetActionType(CommandLst.SaveCommand))?.wStatus == 'A') {
                if (Before_SaveCommand()) {
                    Check_ActionCodeProcess("UPDATE", new ModelBase(), FunctionCd);
                }
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            }
        }

        private async void SavePersonBirthday() {
            this.IsBusy = true;

            var _lst = this.VIPPersonLst.Where(item => item.wIsPresentGift != this.__oldVIPPersonLst?.FirstOrDefault(x => x.RowID == item.RowID)?.wIsPresentGift).ToArray();
            var _personLst = _lst.Select(item => new SetVIPPersonBirthdayResult {
                RowID = item.RowID,
                wIsPresentGift = item.wIsPresentGift,
                wUpdBy = this.UpdateUserRid.GetValueOrDefault(),
                wUpdDt = DateTime.Now
            }).ToArray();

            var _rt = new SetVIPPersonBirthdayRt {
                pVIPPersonLst = _personLst,
                bActionType = 'U',
                bMainCompNo = LoginInfo.wCompMainNo,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => {
                try {
                    return __repository.SetVIPPersonBirthday(_rt);
                } catch (Exception e) {
                    return new SetVIPPersonBirthdayRp { msg = e.Message };
                }
            });

            if (_rp?.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.txtVIPPerson_Save_Success);

                await this.LoadData();
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            this.IsBusy = false;
        }
        #endregion
    }
}
