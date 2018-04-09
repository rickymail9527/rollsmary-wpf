using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class BonusPointsWorkLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusPointsWorkLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public BonusPointsWorkLstViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BONUSPOINTSWORKLST;
            //@@ModuleTitle = Lang.typeBONUSPOINTSWORKLST_Core;
            SetDtlTitleName(Lang.typeBONUSPOINTSWORKLST_Core);
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            base.Run_SearchCommand();
            //LoadData();
            _UcPagerOperateCompLstVM.PageNum = 1;
        }

        public override void Preload() {
            base.Preload();
            Set_CommandEnable(CommandLst.SaveCommand, false);
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }

        public override void Run_AddCommand() {
            base.Run_AddCommand();
            CreatePopup(typeof(BonusPointsLogDtlView).Module.Name, typeof(BonusPointsLogDtlView).FullName, "", new ModelBase() { }, true, ActionType.INSERT, true);
            LoadData();
        }

        public override void Run_ExportCommand() {
            base.Run_ExportCommand();
            string strExtend = "";

            strExtend = string.Format("pReport={0}&pYearMth={1}&pApproveStatus={2}",
                                           "rBonusPointsLog", _spvm.UcDateVM.wYearMth, _spvm.UcList1VM.SelectedValue);
            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBonusPointsLogResult>(pListView);
        //}

        #endregion override

        #region ICommands

        private ICommand _StatusSelectChgCommand;
        public ICommand StatusSelectChgCommand {
            get {
                if (_StatusSelectChgCommand == null) {
                    _StatusSelectChgCommand = new RelayCommand<GetBonusPointsLogResult>(OnStatusSelectChgCommand);
                }
                return _StatusSelectChgCommand;
            }
        }

        private ICommand _RemarkChgCommand;
        public ICommand RemarkChgCommand {
            get {
                if (_RemarkChgCommand == null) {
                    _RemarkChgCommand = new RelayCommand<GetBonusPointsLogResult>(OnRemarkChgCommand);
                }
                return _RemarkChgCommand;
            }
        }

        private ICommand _RealReceiveChgCommand;
        public ICommand RealReceiveChgCommand {
            get {
                if (_RealReceiveChgCommand == null) {
                    _RealReceiveChgCommand = new RelayCommand<GetBonusPointsLogResult>(OnRealReceiveChgCommand);
                }
                return _RealReceiveChgCommand;
            }
        }

        private ICommand _GenCommand;
        public ICommand GenCommand {
            get {
                if (_GenCommand == null) {
                    _GenCommand = new RelayCommand(OnGenCommand);
                }
                return _GenCommand;
            }
        }

        private ICommand _ApproveCommand;
        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand(OnApproveCommand);
                }
                return _ApproveCommand;
            }
        }

        #endregion

        #region properties

        //private UcYearMthViewModel _YearMonthVM;
        //public UcYearMthViewModel YearMonthVM {
        //    get {
        //        if (_YearMonthVM == null) {
        //            _YearMonthVM = new UcYearMthViewModel();
        //            _YearMonthVM.Label = Lang.txtInputPeriod;
        //            _YearMonthVM.BindingPeriodCodeIn = LoginInfo.wPeriodCodeIn;
        //        }
        //        return _YearMonthVM;
        //    }
        //}

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    // 输入期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    // 状态
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ApprovStatusLst.Options, pUcList_ItemListName = Lang.global_txtStatus });
                    _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
                    _spvm.UcDateVM.wYearMthText = Lang.txtInputPeriod;
                    _spvm.UcList1VM.SelectedValue = "N";
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerOperateCompLstVM;
        public UcPagerViewModel UcPagerOperateCompLstVM {
            get {
                if (_UcPagerOperateCompLstVM == null) {
                    _UcPagerOperateCompLstVM = new UcPagerViewModel();
                    _UcPagerOperateCompLstVM.PropertyChanged += UcPagerOperateCompLstVM_PropertyChanged;
                }
                return _UcPagerOperateCompLstVM;
            }
        }

        private ObservableCollection<GetBonusPointsLogResult> _BonusPointLst;
        public ObservableCollection<GetBonusPointsLogResult> BonusPointLst {
            get { return _BonusPointLst; }
            set {
                Set(() => BonusPointLst, ref _BonusPointLst, value);
                // 翻页之后未保存的数据还原
                ChangedLst.ForEach(e => {
                    for (int i = 0, len = BonusPointLst.Count; i < len; i++) {
                        if (e.RowID == BonusPointLst[i].RowID) {
                            BonusPointLst[i] = e;
                            break;
                        }
                    }
                });
            }
        }

        private List<GetBonusPointsLogResult> _OriginalBPLst;
        public List<GetBonusPointsLogResult> OriginalBPLst {
            get {
                if (_OriginalBPLst == null) {
                    _OriginalBPLst = new List<GetBonusPointsLogResult>();
                }
                return _OriginalBPLst;
            }
        }

        private List<GetBonusPointsLogResult> _ChangedLst;
        public List<GetBonusPointsLogResult> ChangedLst {
            get {
                if (_ChangedLst == null) {
                    _ChangedLst = new List<GetBonusPointsLogResult>();
                }
                return _ChangedLst;
            }
        }

        #endregion properties

        #region function

        private async void LoadData() {
            try {
                IsBusy = true;
                var rt = new GetBonusPointsLogRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pStatusA = SearchPanelVM.UcList1VM.SelectedValue,
                    pIsApprove = false,
                    pLineGrp = LoginInfo.wLineGrp,//2017-05-16 R#30577 加上wLineGrp處理
                    bPageNum = UcPagerOperateCompLstVM.PageNum,
                    bPageSize = UcPagerOperateCompLstVM.PageSize
                };
                var rp = await _repository.GetBonusPointsLog(rt);
                if (SysInfo.IsOK(rp.msg)) {
                    BonusPointLst = new ObservableCollection<GetBonusPointsLogResult>(rp.wLst);
                    UcPagerOperateCompLstVM.RecordCount = rp.wLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (BonusPointLst != null && BonusPointLst.Count > 0) {
                        BonusPointLst.Clear();
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void UcPagerOperateCompLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void OnStatusSelectChgCommand(GetBonusPointsLogResult item) {
            UpdateStatus(item);
        }

        private void OnRemarkChgCommand(GetBonusPointsLogResult item) {
            UpdateStatus(item);
        }

        private void OnRealReceiveChgCommand(GetBonusPointsLogResult item) {
            UpdateStatus(item);
        }

        private void UpdateStatus(GetBonusPointsLogResult item) {
            item.wUpdateStatus = Lang.msgInfoRecUpdated;
            if (!OriginalBPLst.Any(q => q.RowID == item.RowID)) {
                var clone = (GetBonusPointsLogResult)RollsMary.Share.Utils.CloneObject(item);
                OriginalBPLst.Add(clone);
                ChangedLst.Add(item);
            }
            Set_CommandEnable(CommandLst.SaveCommand, true);
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                var __guid = DateTime.UtcNow.AddHours(8);
                ChangedLst.ForEach(e => {
                    var original = OriginalBPLst.Where(q => q.RowID == e.RowID).FirstOrDefault();
                    if (original != null) {
                        if (original.wStatusA != e.wStatusA && e.wStatusA == "A") {
                            e.wApproveDt = __guid;
                            e.wApproveBy = UpdateUserRid;
                        }
                    }
                    e.wUpdBy = UpdateUserRid;
                    e.wUpdDt = __guid;
                });

                var rt = new SetBonusPointsLogRt() {
                    wLst = ChangedLst.ToArray(),
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = string.Empty
                };
                var rp = await _repository.SetBonusPointsLog(rt);
                if (SysInfo.IsOK(rp.msg)) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, rp.msg);
                }
                ChangedLst.Clear();
                OriginalBPLst.Clear();
            } finally {
                IsBusy = false;
            }
            LoadData();
        }

        private async void OnGenCommand() {
            try {
                IsBusy = true;
                var rt = new GenBonusPointsRt() {
                    pCompNo = LoginInfo.wCompNo,
                    pYearMth = _spvm.UcDateVM.wYearMth
                };
                var rp = await _repository.GenBonusPoints(rt);
                if (SysInfo.IsOK(rp.msg)) {
                    LoadData();
                } else {
                    //ShowMessage(DialogType.Error, rp.msg);
                    ShowMessage(DialogType.Error, Lang.msgErrFail);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnApproveCommand() {
            CreatePopup(typeof(BonusPointsApproveView).Module.Name, typeof(BonusPointsApproveView).FullName, "", new ModelBase() { bData = _spvm.UcDateVM.wYearMth }, true, ActionType.INSERT, true);
            LoadData();
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension                
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        System.Diagnostics.Process _process = new System.Diagnostics.Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}

        #endregion function
    }
}
