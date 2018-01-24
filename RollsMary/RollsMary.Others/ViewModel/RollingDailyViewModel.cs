using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class RollingDailyViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingDailyViewModel>(TypeKey);
        }

        #region private properties
        private OthersRepository _repository = new OthersRepository();

        private List<GetAgentLevelByUpLvsResult> _AgentLevelLst = new List<GetAgentLevelByUpLvsResult>();

        private List<GetCompanyResult> _CompanyLst = new List<GetCompanyResult>();
        private List<RollingDailyDynamicModel> __sentDailyRollinglst = null;
        private List<GetRollingDailyShareResult> __sentDailyRollingSharelst = null;
        private int __totalSms = 0;
        private int __running = 0;
        #endregion private properties

        public RollingDailyViewModel() {
            VisRollingDaily = VisRollingDailyShare = Visibility.Collapsed;
        }

        #region getters and setters
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowDate = true, pDate_DateText = Lang.txtExpireDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RollsMary.Share.Global.OptionLst.OthersTypeLst.Options, pUcList_ItemListName = Lang.global_GroupBy });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.AgentListCode, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private string __wTestNumber;
        public string wTestNumber { get { return __wTestNumber; } set { Set(() => wTestNumber, ref __wTestNumber, value); } }

        private Int32 __wDataRecord;
        public Int32 wDataRecord { get { return __wDataRecord; } set { Set(() => wDataRecord, ref __wDataRecord, value); } }

        private Visibility __VisRollingDaily;
        public Visibility VisRollingDaily { get { return __VisRollingDaily; } set { Set(() => VisRollingDaily, ref __VisRollingDaily, value); } }

        private Visibility __VisRollingDailyShare;
        public Visibility VisRollingDailyShare { get { return __VisRollingDailyShare; } set { Set(() => VisRollingDailyShare, ref __VisRollingDailyShare, value); } }

        private ObservableCollection<RollingDailyDynamicModel> __RollingItemList;
        public ObservableCollection<RollingDailyDynamicModel> RollingItemList { get { return __RollingItemList; } set { Set(() => RollingItemList, ref __RollingItemList, value); } }

        private ObservableCollection<RollingDailyDynamicModel> __RollingTitle;
        public ObservableCollection<RollingDailyDynamicModel> RollingTitle { get { return __RollingTitle; } set { Set(() => RollingTitle, ref __RollingTitle, value); } }

        private ObservableCollection<GetRollingDailyShareResult> __RollingDailyShareLst;
        public ObservableCollection<GetRollingDailyShareResult> RollingDailyShareLst { get { return __RollingDailyShareLst; } set { Set(() => RollingDailyShareLst, ref __RollingDailyShareLst, value); } }

        #endregion getters and setters

        #region ICommands
        private ICommand __SmsCommand;
        public ICommand SmsCommand {
            get {
                if (__SmsCommand == null) {
                    __SmsCommand = new RelayCommand(OnSmsSendCommand);
                }
                return __SmsCommand;
            }
        }
        private ICommand __ChkAllCommand;
        public ICommand ChkAllCommand {
            get {
                if (__ChkAllCommand == null) {
                    __ChkAllCommand = new RelayCommand<bool>((value) => ChkAll(value));
                }
                return __ChkAllCommand;
            }
        }
        #endregion ICommands

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROLLINGDAILY;
            ModuleTitle = Lang.typeROLLINGDAILY_Core;
            TitleName = Lang.typeROLLINGDAILY_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (!base.CheckRollingIsAllowToUseThisFunction()) {
                return;
            }
            SetInitSearchPanel();
            LoadCompany();
            LoadFilterLst();
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bActionType == ActionType.SMS) {
                if (_spvm.UcList1VM.SelectedItem.Key == "AGENT") {
                    //Agent
                    foreach (RollingDailyDynamicModel _data in RollingItemList.Where(q => q.wIsSelected == "Y")) {
                        if (string.IsNullOrEmpty(wTestNumber)) {
                            _data.wTelNo = "";
                        } else {
                            _data.wTelNo = wTestNumber;
                        }
                        __sentDailyRollinglst = new List<RollingDailyDynamicModel>(RollingItemList.Where(q => q.wIsSelected == "Y"));
                        __totalSms = __sentDailyRollinglst.Count();
                    }
                } else {
                    //股東
                    foreach (GetRollingDailyShareResult _data in RollingDailyShareLst.Where(q => q.wIsSelected == "Y")) {
                        if (string.IsNullOrEmpty(wTestNumber)) {
                            _data.wTelNo = "";
                        } else {
                            _data.wTelNo = wTestNumber;
                        }
                        __sentDailyRollingSharelst = new List<GetRollingDailyShareResult>(RollingDailyShareLst.Where(q => q.wIsSelected == "Y"));
                        __totalSms = __sentDailyRollingSharelst.Count();
                    }
                }
                __running = 0;
                IsBusy = true;
                SendSms();
            }

        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRollingDailyShareResult>(pListView);
        //}

        #endregion public functions

        #region private functions
        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_spvm.UcList1VM.SelectedItem.Key == "AGENT") {
                VisRollingDaily = Visibility.Visible;
                VisRollingDailyShare = Visibility.Collapsed;
            } else {
                VisRollingDaily = Visibility.Collapsed;
                VisRollingDailyShare = Visibility.Visible;
            }
        }
        private void SetInitSearchPanel() {
            //Set ListView Visible
            VisRollingDaily = Visibility.Visible;
            VisRollingDailyShare = Visibility.Collapsed;
            _spvm.UcDateVM.wDate = DateTime.UtcNow.AddHours(8).AddDays(-1);
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(x => x.Key == "AGENT").FirstOrDefault();
        }

        private async void LoadCompany() {
            GetCompanyRt _rt = new GetCompanyRt() { bPageNum = 1, bPageSize = Int32.MaxValue };
            GetCompanyRp _u = await _repository.GetCompany(_rt);
            if (_u.wRecordCount > 0) {
                List<GetCompanyResult> _Companies = _u.wLst.ToList();
                _Companies = _Companies.Where(e => e.wStatus.Equals('A') && e.wRollingSeq.HasValue).OrderBy(e => e.wRollingSeq).ToList();
                foreach (GetCompanyResult Company in _Companies) {
                    string[] _aryCurrCode = Company.wCurrCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    _aryCurrCode = _aryCurrCode.Distinct().ToArray();
                    foreach (var aryCurrCode in _aryCurrCode) {
                        GetCompanyResult _CompLst = new GetCompanyResult() {
                            wCName = Company.wCName,
                            wCompNo = Company.wCompNo,
                            wCurrCode = aryCurrCode,
                            wRollingSeq = Company.wRollingSeq
                        };
                        _CompanyLst.Add(_CompLst);
                    }
                }
                List<CompanyRolling> _Comps = new List<CompanyRolling>();
                foreach (GetCompanyResult _comp in _CompanyLst) {
                    CompanyRolling com = new CompanyRolling();
                    string _cName = _comp.wCName;
                    if (_comp.wCurrCode != "HKD") {
                        _cName += _comp.wCurrCode;
                    }
                    com.wCompCName = _cName;
                    _Comps.Add(com);
                }
                RollingTitle = new ObservableCollection<RollingDailyDynamicModel>() { new RollingDailyDynamicModel() { wRolling = _Comps } };
            }
            //LoadData();
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                if (_spvm.UcList1VM.SelectedItem.Key == "AGENT") {
                    GetRollingDailyDynamicRt _rt = new GetRollingDailyDynamicRt() { pDate = _spvm.UcDateVM.wDate ?? LoginInfo.wInputDate, pLineGrp = LoginInfo.wLineGrp };
                    GetRollingDailyDynamicRp _u = await _repository.GetRollingDailyDynamic(_rt);
                    if (_u.wRecordCount > 0) {
                        List<GetRollingDailyDynamicResult> _GetRollingDailyLst = new List<GetRollingDailyDynamicResult>();
                        List<RollingDailyDynamicModel> _RollingDailyItemLst = new List<RollingDailyDynamicModel>();
                        _GetRollingDailyLst = _u.wLst.ToList();
                        if (_GetRollingDailyLst.Count > 0 && _CompanyLst.Count > 0) {
                            foreach (GetRollingDailyDynamicResult _rec in _GetRollingDailyLst.Where(p => p.wDailyTotal > 0).GroupBy(p => new { p.wAgentCodeIn }).Select(p => p.First()).ToList()) {
                                List<CompanyRolling> _crlst = new List<CompanyRolling>();
                                List<GetRollingDailyDynamicResult> _Complist = _GetRollingDailyLst.Where(p => p.wAgentCodeIn.Equals(_rec.wAgentCodeIn)).ToList();

                                for (int i = 0; i < _CompanyLst.Count; i++) {
                                    CompanyRolling _cr = new CompanyRolling();
                                    if (_Complist.Where(q => q.wCompNo == _CompanyLst[i].wCompNo && q.wCurrCode == _CompanyLst[i].wCurrCode).Count() > 0) {
                                        var _foundrec = _GetRollingDailyLst.Where(p => p.wAgentCodeIn.Equals(_rec.wAgentCodeIn) && p.wCompNo == _CompanyLst[i].wCompNo && p.wCurrCode == _CompanyLst[i].wCurrCode);
                                        _cr.wCompNo = _foundrec.Select(p => p.wCompNo).First();
                                        _cr.wCompCName = _CompanyLst[i].wCName;
                                        _cr.wCurrCode = _foundrec.Select(p => p.wCurrCode).First();
                                        _cr.wDailyTotal = _foundrec.Select(p => p.wDailyTotal.HasValue ? p.wDailyTotal.Value : 0).First();
                                        _cr.wCompRolling = _foundrec.Select(p => p.wCompRolling.HasValue ? p.wCompRolling.Value : 0).First();
                                        _cr.wMthlyTotal = _foundrec.Select(p => p.wMthlyTotal.HasValue ? p.wMthlyTotal.Value : 0).First();

                                    } else {
                                        _cr.wCompNo = _CompanyLst[i].wCompNo;
                                        _cr.wCompCName = _CompanyLst[i].wCName;
                                        _cr.wCurrCode = "";
                                        _cr.wDailyTotal = 0;
                                        _cr.wCompRolling = 0;
                                        _cr.wMthlyTotal = 0;
                                    }
                                    _crlst.Add(_cr);
                                    //}
                                }
                                if (_crlst.Count != 0) { //do not add row record if there is no company record
                                    RollingDailyDynamicModel _rd = new RollingDailyDynamicModel();
                                    _rd.RowID = _rec.RowID.Value;
                                    _rd.wIsSelected = _rec.wIsSelected;
                                    _rd.wAgentCode = _rec.wAgentCode;
                                    _rd.wAgentCode_Display = _rec.wAgentCode_Display;
                                    _rd.wAgentCodeIn = _rec.wAgentCodeIn;
                                    _rd.wCName = _rec.wCName;
                                    _rd.wCreateDate = _rec.wCreateDate;
                                    _rd.wTelSMS_Roll = _rec.wTelSMS_Roll;
                                    _rd.wDailyTotal = _crlst.Sum(p => p.wDailyTotal);
                                    _rd.wMthlyTotal = _crlst.Sum(p => p.wMthlyTotal);
                                    _rd.wRolling = _crlst;
                                    _RollingDailyItemLst.Add(_rd);
                                }
                            }
                            RollingItemList = new ObservableCollection<RollingDailyDynamicModel>(_RollingDailyItemLst);
                            wDataRecord = RollingItemList.Count;
                            if (_spvm != null) {
                                _spvm.ShowShortSearchPanel();
                            }
                        }
                    } else {
                        if (RollingItemList != null) {
                            RollingItemList.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        wDataRecord = 0;
                    }
                } else {
                    GetRollingDailyShareRt _rt = new GetRollingDailyShareRt() { pDate = _spvm.UcDateVM.wDate ?? LoginInfo.wInputDate, pLineGrp = LoginInfo.wLineGrp };
                    GetRollingDailyShareRp _u = await _repository.GetRollingDailyShare(_rt);
                    if (_u.wRecordCount > 0) {
                        RollingDailyShareLst = new ObservableCollection<GetRollingDailyShareResult>(_u.wLst);
                        wDataRecord = RollingDailyShareLst.Count;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (RollingDailyShareLst != null) {
                            RollingDailyShareLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        wDataRecord = 0;
                    }
                }
                LoadAgentLevel();
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAgentLevel() {
            if (_spvm.UcAgentListVM.AgentList != null && _spvm.UcAgentListVM.AgentList.Count != 0) {
                string _filterAgentCodeIn = "";
                foreach (RollsMary.Base.BaseService.GetAgentByAgentCodeResult _agent in _spvm.UcAgentListVM.AgentList) {
                    _filterAgentCodeIn += _agent.wAgentCodeIn + "|";
                }
                GetAgentLevelByUpLvsRt _rt = new GetAgentLevelByUpLvsRt() { pAgentCodeIns = _filterAgentCodeIn };
                GetAgentLevelByUpLvsRp _u = await _repository.GetAgentLevelByUpLvs(_rt);
                if (_u.wRecordCount > 0) {
                    _AgentLevelLst = _u.wLst.ToList();
                } else {
                    if (_AgentLevelLst != null) {
                        _AgentLevelLst = new List<GetAgentLevelByUpLvsResult>();
                    }
                }
            } else {
                _AgentLevelLst = new List<GetAgentLevelByUpLvsResult>();
            }
            CheckAgentLevel();
        }

        //sms command
        private void OnSmsSendCommand() {
            if (((RollingItemList == null || !RollingItemList.Where(q => q.wIsSelected == "Y").Any()) && VisRollingDaily == Visibility.Visible)
                || ((RollingDailyShareLst == null || !RollingDailyShareLst.Where(q => q.wIsSelected == "Y").Any()) && VisRollingDailyShare == Visibility.Visible)) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoNorecord);
                return;
            } else {
                Check_ActionCodeProcess("SMS", new ModelBase() { bRowID = -1, bActionType = ActionType.SMS });
            }
        }

        //SMS
        private void SendSms() {
            if (__running < __totalSms) {
                if (_spvm.UcList1VM.SelectedItem.Key == "AGENT") {
                    RollingDailyDynamicModel _data = __sentDailyRollinglst[__running];
                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = _data.wAgentCodeIn;
                    _smsModel.RowID = -1;
                    _smsModel.SMSType = SMSTemplateType.SMS_ROLLDAILY;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.pTelNo = _data.wTelNo;
                    _smsModel.pDate = _spvm.UcDateVM.wDate ?? DateTime.Now;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);
                } else {
                    var _data = __sentDailyRollingSharelst[__running];
                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = _data.wAgentCodeIn;
                    _smsModel.RowID = -1;
                    _smsModel.SMSType = SMSTemplateType.SMS_ROLLDAILYSHARE;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.pTelNo = _data.wTelNo;
                    _smsModel.pDate = _spvm.UcDateVM.wDate ?? DateTime.Now;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);
                }

                __running = __running + 1;
                SendSms();
            } else {
                if (__running > 0) {
                    ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
                }
                IsBusy = false;
            }
        }
        private void ChkAll(bool flag) {
            if (VisRollingDaily == Visibility.Visible) {
                if (RollingItemList != null) {
                    foreach (RollingDailyDynamicModel item in RollingItemList) {
                        item.wIsSelected = flag ? "Y" : "N";
                    }
                }

            } else {
                if (RollingDailyShareLst != null) {
                    foreach (GetRollingDailyShareResult item in RollingDailyShareLst) {
                        item.wIsSelected = flag ? "Y" : "N";
                    }
                }
            }

        }

        private void CheckAgentLevel() {
            if (VisRollingDaily == Visibility.Visible && RollingItemList != null) {
                foreach (RollingDailyDynamicModel _data in RollingItemList) {
                    if (_AgentLevelLst.Where(q => q.wAgentCodeIn == _data.wAgentCodeIn).Any()) {
                        _data.wIsSelected = "N";
                    }
                }
            } else {
                if (RollingDailyShareLst != null) {
                    foreach (GetRollingDailyShareResult _data in RollingDailyShareLst) {
                        if (_AgentLevelLst.Where(q => q.wAgentCodeIn == _data.wAgentCodeIn).Any()) {
                            _data.wIsSelected = "N";
                        }
                    }
                }
            }
        }

        private async void LoadFilterLst() {
            var rt = new GetRollingDaily_FilterListRt() {
                pLineGrp = LoginInfo.wLineGrp,
                pLocation = LoginInfo.wLocation
            };
            var rp = await _repository.GetRollingDaily_FilterList(rt);
            if (SysInfo.IsOK(rp.msg)) {
                var lst = new List<Base.BaseService.GetAgentByAgentCodeResult>();
                foreach (var e in rp.wLst) {
                    lst.Add(e.CastWithPropertyNames<RollsMary.Base.BaseService.GetAgentByAgentCodeResult>());
                }
                _spvm.UcAgentListVM.AppendAgentLst(lst);
            }
        }



        #endregion private functions
    }
}
