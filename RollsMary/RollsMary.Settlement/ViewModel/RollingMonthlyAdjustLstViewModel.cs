using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Model.Messages;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    /// <summary>
    /// 轉碼月轉換
    /// </summary>
    public class RollingMonthlyAdjustLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingMonthlyAdjustLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public RollingMonthlyAdjustLstViewModel(ISettlementRepository repository) {

            _repository = repository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }
        #endregion

        #region getters and setters
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtExpireDate, pText_Type = TextType.YEARMTH });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 100;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetRollingAgentForMonthlyAdjustResult> _RollingAgentForMonthlyAdjustResult;
        public ObservableCollection<GetRollingAgentForMonthlyAdjustResult> RollingAgentForMonthlyAdjustResult {
            get { return _RollingAgentForMonthlyAdjustResult; }
            set { Set(() => RollingAgentForMonthlyAdjustResult, ref _RollingAgentForMonthlyAdjustResult, value); }
        }

        private string _TxtTotalRolling;
        public string TxtTotalRolling {
            get { return _TxtTotalRolling; }
            set { Set(() => TxtTotalRolling, ref _TxtTotalRolling, value); }
        }

        private string _TxtTotalCash;
        public string TxtTotalCash {
            get { return _TxtTotalCash; }
            set { Set(() => TxtTotalCash, ref _TxtTotalCash, value); }
        }

        private string _TxtTotalCapital;
        public string TxtTotalCapital {
            get { return _TxtTotalCapital; }
            set { Set(() => TxtTotalCapital, ref _TxtTotalCapital, value); }
        }

        private string _TxtTotalIOU;
        public string TxtTotalIOU {
            get { return _TxtTotalIOU; }
            set { Set(() => TxtTotalIOU, ref _TxtTotalIOU, value); }
        }

        private string _TxtTotalCIOU;
        public string TxtTotalCIOU {
            get { return _TxtTotalCIOU; }
            set { Set(() => TxtTotalCIOU, ref _TxtTotalCIOU, value); }
        }

        private string _TxtTotalMIOU;
        public string TxtTotalMIOU {
            get { return _TxtTotalMIOU; }
            set { Set(() => TxtTotalMIOU, ref _TxtTotalMIOU, value); }
        }

        //控制wDisplayPlayType的可見性
        //private string _wDisplayPlayType = "N";
        //public string wDisplayPlayType { get { return _wDisplayPlayType; } set { Set(() => wDisplayPlayType, ref _wDisplayPlayType, value); } }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetRollingAgentForMonthlyAdjustResult>(OnEditCommand);
                }
                return _editGrid;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }



        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLINGMONTHLYADJUSTLST;
            //@@ModuleTitle = Lang.typeROLLINGMONTHLYADJUSTLST_Core;
            this.TitleName = Lang.typeROLLINGMONTHLYADJUSTLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (!base.CheckRollingIsAllowToUseThisFunction()) {
                return;
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override bool Before_SaveCommand() {
            if (RollingAgentForMonthlyAdjustResult != null) {
                GetRollingAgentForMonthlyAdjustResult _problem = new GetRollingAgentForMonthlyAdjustResult();
                if (!CheckAllSum(ref _problem)) {
                    ShowMessage(DialogType.Error, Lang.global_MsgErrAmountDifferent + "(" + _problem.wAgentCode + " " + _problem.wAgentCName + ")");
                    return false;
                }
            } else {
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {


            SaveData();
            base.Run_SaveCommand();

        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRollingAgentForMonthlyAdjustResult>(pListView);
        //}

        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetRollingAgentForMonthlyAdjustRt pRt = new GetRollingAgentForMonthlyAdjustRt();
                pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                if (_spvm.UcCompanyVM.wCompNo == 0)
                    pRt.pCompNo = null;
                pRt.pYearMonth = _spvm.wText1;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                pRt.bSort = "";
                pRt.pLineGrp = LoginInfo.wLineGrp;//2017-05-03參考舊版，設置pLineGrp

                //if (SysInfo.IsManilaComp(_spvm.UcCompanyVM.wCompNo)) {
                //    wDisplayPlayType = "Y";
                //}

                HideColumns = SysInfo.IsAllSelectRollModeComp(_spvm.UcCompanyVM.wCompNo) ? "" : "5";

                GetRollingAgentForMonthlyAdjustRp _rp = new GetRollingAgentForMonthlyAdjustRp();
                _rp = await _repository.GetRollingAgentForMonthlyAdjust(pRt);
                if (_rp.wRecordCount > 0) {
                    RollingAgentForMonthlyAdjustResult = new ObservableCollection<GetRollingAgentForMonthlyAdjustResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = RollingAgentForMonthlyAdjustResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (RollingAgentForMonthlyAdjustResult != null) {
                        RollingAgentForMonthlyAdjustResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                if (RollingAgentForMonthlyAdjustResult != null && RollingAgentForMonthlyAdjustResult.Count > 0) {
                    /*
                    decimal? _zCapital = RollingAgentForMonthlyAdjustResult.Sum(q => (q.wZCapitalShare ?? 0));
                    decimal? _zCash = RollingAgentForMonthlyAdjustResult.Sum(q => (q.wZCapitalCash ?? 0));
                    decimal? _zIOU = RollingAgentForMonthlyAdjustResult.Sum(q => (q.wZCapitalIOU ?? 0));
                    decimal? _zCIOU = RollingAgentForMonthlyAdjustResult.Sum(q => (q.wZCapitalCIOU ?? 0));
                    decimal? _zTotal = _zCapital + _zCash + _zIOU + _zCIOU;

                    TxtTotalRolling = (((RollingAgentForMonthlyAdjustResult.Sum(q => (q.wRolling ?? 0))) + _zTotal ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalCash = ((RollingAgentForMonthlyAdjustResult.Sum(q => q.wACapitalCash) / Utils.AmtBase()) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalCapital = ((RollingAgentForMonthlyAdjustResult.Sum(q => q.wACapitalShare) / Utils.AmtBase()) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalIOU = ((RollingAgentForMonthlyAdjustResult.Sum(q => q.wACapitalIOU) / Utils.AmtBase()) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalCIOU = ((RollingAgentForMonthlyAdjustResult.Sum(q => q.wACapitalCIOU) / Utils.AmtBase()) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
					*/
                    GetRollingAgentForMonthlyAdjustResult _temp = RollingAgentForMonthlyAdjustResult.FirstOrDefault();
                    TxtTotalRolling = ((_temp.wTotalRolling ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalCash = ((_temp.wTotalCash ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalCapital = ((_temp.wTotalCapital ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalIOU = ((_temp.wTotalIOU ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalCIOU = ((_temp.wTotalCIOU ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                    TxtTotalMIOU = ((_temp.wTotalMIOU ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            if (RollingAgentForMonthlyAdjustResult != null) {
                //這裡調用保存sp
                GetRollingAgentForMonthlyAdjustResult _problem = new GetRollingAgentForMonthlyAdjustResult();
                List<GetRollingAgentForMonthlyAdjustResult> _tempList = new List<GetRollingAgentForMonthlyAdjustResult>();
                if (!CheckAllSum(ref _problem)) {
                    ShowMessage(DialogType.Error, Lang.global_MsgErrAmountDifferent + "(" + _problem.wAgentCode + " " + _problem.wAgentCName + ")");
                }

                //需要一次一次的Set，因为每次Set可能需要很久
                string _rtn = string.Empty;
                ObservableCollection<ErrorMessageLstViewResult> ErrorMessageResult = new ObservableCollection<ErrorMessageLstViewResult>();
                ErrorMessageLstViewResult TempErrorMessageResult;
                //int _CurrentCount = 0;
                GetRollingAgentForMonthlyAdjustResult temp;
                for (int i = 0; i < RollingAgentForMonthlyAdjustResult.Count; i++) {
                    temp = RollingAgentForMonthlyAdjustResult[i];
                    temp.wUpdBy = base.UpdateUserRid ?? 0;
                    _tempList.Add(temp);
                    _rtn = await _repository.SetProcessRollingAgentForMonthlyAdjust(_tempList, 'U');
                    if (_rtn == "OK") {
                        //ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        RollingAgentForMonthlyAdjustResult.RemoveAt(i);
                        i--;
                    } else {
                        //ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                        //break;//失败之后就停止，不需要重新加载
                        TempErrorMessageResult = new ErrorMessageLstViewResult();
                        TempErrorMessageResult.wAgentCode = temp.wAgentCode;
                        TempErrorMessageResult.wChipCode = temp.wChipCode;
                        TempErrorMessageResult.wErrMsg = _rtn;
                        ErrorMessageResult.Add(TempErrorMessageResult);
                    }
                    _tempList.Remove(temp);
                }

                if (RollingAgentForMonthlyAdjustResult != null && RollingAgentForMonthlyAdjustResult.Count == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    //ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ErrMsg);
                    CreatePopup(typeof(RollsMary.Settlement.View.ShowErrorMsgLstView), "ShowErrorMsgLst", new LstViewErrorMessage() {
                        ErrorMessageResult = ErrorMessageResult,
                    }, true);
                }

                //string _rtn = await _repository.SetProcessRollingAgentForMonthlyAdjust(_tempList, 'U');
                //if (_rtn == "OK") {
                //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //    LoadData();//成功之後要重新加載
                //}
                //else {
                //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                //}
            }
        }

        private void SetInitSearchPanel() {
            _spvm.wText1 = (DateTime.UtcNow.AddHours(8).AddDays(1).Month != DateTime.UtcNow.AddHours(8).Month) ? DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH) : DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
            if (string.IsNullOrEmpty(LoginInfo.wLineGrp))
                _spvm.UcCompanyVM.wIsEnabled = false;
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void OnEditCommand(GetRollingAgentForMonthlyAdjustResult item) {
            if (item != null) {
                item.wACapitalCash = item.wCapitalCash ?? 0;
                item.wACapitalShare = item.wCapitalShare ?? 0;
                item.wACapitalIOU = item.wCapitalIOU ?? 0;
                item.wACapitalCIOU = item.wCapitalCIOU ?? 0;
                item.wACapitalMIOU = item.wCapitalMIOU ?? 0;
            }
        }


        private bool CheckAllSum(ref GetRollingAgentForMonthlyAdjustResult problemRow) {
            foreach (GetRollingAgentForMonthlyAdjustResult _data in RollingAgentForMonthlyAdjustResult) {
                if (_data.wRolling != _data.wACapitalCash + _data.wACapitalCIOU + _data.wACapitalIOU + _data.wACapitalShare + _data.wACapitalMIOU) {
                    problemRow = _data;
                    return false;
                }
            }
            return true;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.ROLLINGMONTHLYADJUSTLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }
        }


        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "月結 - 轉碼月轉換 - 戶主";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.ROLLINGMONTHLYADJUSTLST, bType = "ShowNameColumn" }, ViewModelCode.ROLLINGMONTHLYADJUSTLST);

                SearchStr = "";

            }
        }


        #endregion
    }
}
