using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share;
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
    public class SettleTranInstantLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                //_spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                _spvm.PropertyChanged -= _spvm_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranInstantLstViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository;
        private PageActionType __pageActionType;
        private string __remarkCancel = string.Empty;
        private long? __authByUserRID;
        private long __updByUserRID;
        private GetSettleTranInstantResult __rtnResult;
        #endregion

        public SettleTranInstantLstViewModel(ISettlementRepository repository) {
            __repository = repository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowRecNameColumnCommand = new RelayCommand(OnShowRecNameColumnCommand);
        }
        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 1,
                        pText_Text = Lang.global_txtYearMth,
                        pText_Type = TextType.YEARMTH,
                        pText_MaxLength = 6,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //狀態
                    List<Option> options1 = new List<Option>();
                    options1.Add(new Option() { Key = "", Title = Lang.global_txtAll });
                    options1.Add(new Option() { Key = "NORMAL", Title = Lang.global_eSettleTranStatusOpt_C });
                    options1.Add(new Option() { Key = "VOID", Title = Lang.txtCancel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 2,
                        pUcList_ItemListName = Lang.wStatus,
                        pUcList_ItemList = options1,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 3,
                        pAgentCode_Text = Lang.global_txtAgent,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //中文姓名
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 4,
                        pText_Text = Lang.global_txtCName,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pVisibility = true,
                        pSeq = 5,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //出量地點
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        pVisibility = true,
                        pSeq = 6,
                        pCompIsShowLocation = false,
                        pCompIsShowComp = false,
                        pCompIsShowCurrCode = false,
                        pCompIsShowAllLocation = false,
                        pParentPanel = ParentPanel.NormalPanel,
                    });

                    //類型
                    List<Option> options2 = new List<Option>();
                    options2.Add(new Option() { Key = "", Title = Lang.global_txtAll });
                    options2.Add(new Option() { Key = "MI", Title = Lang.txtMonSettle });
                    options2.Add(new Option() { Key = "I", Title = Lang.txtQuickSettle });
                    options2.Add(new Option() { Key = "RI", Title = Lang.txtRCSettle });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 7,
                        pUcList_ItemListName = Lang.wTranType,
                        pUcList_ItemList = options2,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //會員卡
                    List<Option> options3 = new List<Option>();
                    options3.Add(new Option() { Key = "ALL", Title = Lang.global_txtAll });
                    options3.Add(new Option() { Key = "", Title = Lang.txtNotVIP });
                    options3.Add(new Option() { Key = "ROYALTY", Title = Lang.txtEliteRoyaltyCard });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList3,
                        pVisibility = true,
                        pSeq = 8,
                        pUcList_ItemListName = Lang.txtMemberCard,
                        pUcList_ItemList = options3,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.UcDateTimePeriodVM.wToDateTime = (Utils.Now > (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate)) ? Utils.Now : (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate);
                    _spvm.UcCompanyVM.wCompanyText = Lang.wPaidCompCName;
                    //_spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
                }
                return _spvm;
            }
        }


        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private string _wSettleCommission;
        public string wSettleCommission { get { return _wSettleCommission; } set { Set(() => wSettleCommission, ref _wSettleCommission, value); } }

        private ObservableCollection<GetSettleTranInstantResult> _SettleTranLst;
        public ObservableCollection<GetSettleTranInstantResult> SettleTranLst { get { return _SettleTranLst; } set { Set(() => SettleTranLst, ref _SettleTranLst, value); } }

        private ObservableCollection<GetSettleTranInstantResult> _SettleLst;
        public ObservableCollection<GetSettleTranInstantResult> SettleLst { get { return _SettleLst; } set { Set(() => SettleLst, ref _SettleLst, value); } }

        #region ICommand

        private ICommand _PrintCommand;
        public ICommand PrintCommand {
            get {
                if (_PrintCommand == null) {
                    _PrintCommand = new RelayCommand<object>(OnPrintCommand);
                }
                return _PrintCommand;
            }
        }

        private ICommand _ReprintCommand;
        public ICommand ReprintCommand {
            get {
                if (_ReprintCommand == null) {
                    _ReprintCommand = new RelayCommand<object>(OnReprintCommand);
                }
                return _ReprintCommand;
            }
        }

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand<object>(OnCancelCommand);
                }
                return _CancelCommand;
            }
        }

        private ICommand _PreviewCommand;
        public ICommand PreviewCommand {
            get {
                if (_PreviewCommand == null) {
                    _PreviewCommand = new RelayCommand<object>(OnPreviewCommand);
                }
                return _PreviewCommand;
            }
        }

        private ICommand _ViewRollDtlCommand;
        public ICommand ViewRollDtlCommand {
            get {
                if (_ViewRollDtlCommand == null) {
                    _ViewRollDtlCommand = new RelayCommand<object>(OnViewRollDtlCommand);
                }
                return _ViewRollDtlCommand;
            }
        }

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowRecNameColumnCommand { get; private set; }

        private bool __VisRecNameColumn = false;

        public bool VisRecNameColumn {
            get { return __VisRecNameColumn; }
            set { Set(() => VisRecNameColumn, ref __VisRecNameColumn, value); }
        }

        //private ICommand _RecByCNameCommand;
        //public ICommand RecByCNameCommand {
        //    get {
        //        if (_RecByCNameCommand == null) {
        //            _RecByCNameCommand = new RelayCommand<object>(OnRecByCNameCommand);
        //        }
        //        return _RecByCNameCommand;
        //    }
        //}

        #endregion

        #endregion getter and setter

        #region public functions

        public override void Preload() {
            SetInitSearchPanel();
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLETRANINSTANTLST;
            //@@ModuleTitle = Lang.typeSETTLETRANINSTANTLST_Core;
            TitleName = Lang.typeSETTLETRANINSTANTLST_Core;
            this.TitleName = Lang.typeSETTLETRANINSTANTLST_Core;
            base.Set_ViewModel();
        }

        public override void Run_ResetCommand() {
            SetInitSearchPanel();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.SETTLETRANINSTANTLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }

                if (pParam.bType == "ShowRecNameColumn") {
                    VisRecNameColumn = true;
                    return;
                }
            } else
                switch (__pageActionType) {
                //不採取任何操作
                case PageActionType.Print:
                    if (pParam.bData != null) {
                        GetSettleTranInstantResult _data = pParam.bData as GetSettleTranInstantResult;
                        ConfirmPrint(base.UpdateUserRid ?? 0, _data.wSettleTranNo, pParam);
                    }
                    break;
                case PageActionType.Delete:
                    if (pParam.bData != null) {
                        GetSettleTranInstantResult _data = pParam.bData as GetSettleTranInstantResult;
                        if (_data.wInstantVersion == "V2")
                            DeleteDataV2(_data);
                        else if (_data.wInstantVersion == "V3")
                            DeleteDataV3(_data);
                        else
                            DeleteData(_data);

                        SaveData(_data);
                    }
                    break;
                }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pRtn is SettleRemarkMessage) {
                    var _obj = pRtn as SettleRemarkMessage;
                    var _data = _obj.bData as GetSettleTranResult;
                    if (_obj.AuthByUserRID != null) __authByUserRID = _obj.AuthByUserRID;
                    __updByUserRID = _obj.UpdByUserRid;
                    if (!String.IsNullOrEmpty(_obj.CancelRemark)) __remarkCancel = _obj.CancelRemark;
                    __pageActionType = PageActionType.Delete;
                    Check_ActionCodeProcess("SEARCH", new ModelBase() { bData = __rtnResult });
                }
            } else {
                //LoadData();
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetSettleTranInstantResult>(pListView);
        //}



        #endregion

        #region private functions

        private void SetInitSearchPanel() {
            _spvm.Reset();
            _spvm.UcList3VM.SelectedItem.Key = "ALL";
            _spvm.wText1 = LoginInfo.wInputDate.Value.ToString(ConstantString.STR_DATE_YEARMTH);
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

        void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //if (e.PropertyName == "wText1") {
            //    LoadData();
            //}
        }

        /* 並不需要輸完戶口就搜索
        void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                //LoadData();
                _UcPagerVM.PageNum = 1;
            }
        }
        */

        private async void LoadData() {
            try {
                IsBusy = true;
                if (_spvm.wText1 != null && _spvm.wText1.Length == 6) {
                    GetSettleTranInstantRt _rt = new GetSettleTranInstantRt() {
                        pYearMth = _spvm.wText1,
                        pUserLineGrp = LoginInfo.wLineGrp,
                        pAgentCodeIn = _spvm.UcAgentCodeVM.AgentData == null ? "" : _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn,
                        pPaidCompNo = _spvm.UcCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : _spvm.UcCompanyVM.SelectedCompany.wCompNo,
                        bCageCodeIn = _spvm.UcCompanyVM.SelectedCompany == null ? LoginInfo.wCageCodeIn : _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn,
                        pAgentCName = _spvm.wText2,
                        pFromDt = _spvm.UcDateTimePeriodVM.wFmDate,
                        pToDt = _spvm.UcDateTimePeriodVM.wToDate,
                        pType = _spvm.UcList1VM.SelectedItem.Key,
                        pSettleType = _spvm.UcList2VM.SelectedItem.Key,
                        pEliteMember = _spvm.UcList3VM.SelectedItem.Key == "ALL" ? "" : _spvm.UcList3VM.SelectedItem.Key
                    };
                    GetSettleTranInstantRp _u = await __repository.GetSettleTranInstant(_rt);
                    if (_u.wRecordCount > 0) {
                        SettleTranLst = new ObservableCollection<GetSettleTranInstantResult>(_u.wLst.OrderByDescending(q => q.wCurDateTime));
                        wSettleCommission = (SettleTranLst.Where(q => q.wType == "NORMAL")
                                                        .Sum(q => q.wCommissionCutoff).Value / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        UcPagerVM.RecordCount = SettleTranLst.Count;
                        LoadDataByPager();
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (SettleTranLst != null) {
                            SettleTranLst.Clear();
                        }
                        if (SettleLst != null) {
                            SettleLst.Clear();
                        }
                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDataByPager() {
            int _skipCount = (UcPagerVM.PageNum > 1 ? UcPagerVM.PageNum - 1 : 0) * UcPagerVM.PageSize;
            int _takeCount = UcPagerVM.PageSize;
            SettleLst = new ObservableCollection<GetSettleTranInstantResult>(SettleTranLst.Skip(_skipCount).Take(_takeCount));
        }

        private void OnPrintCommand(object pData) {
            IsBusy = true;
            __pageActionType = PageActionType.Print;
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() { bData = pData });

        }

        //打印PDF
        private void OnReprintCommand(object pData) {
            if (pData != null) {
                GetSettleTranInstantResult _data = pData as GetSettleTranInstantResult;
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;
                string _strExtend;
                string strReportName;
                _strExtend = "";
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V2", "") == "Y" && _data.wInstantVersion == "V2") {
                    strReportName = "rSettleTranInstantV2";

                } else if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V3", "") == "Y" && _data.wInstantVersion == "V3") {
                    strReportName = "rSettleTranInstantV3";
                } else {
                    strReportName = "rSettleTranInstant";
                    if (_data.wCompLocationGrp != "mac01")
                        strReportName += "_Foregin";
                }
                /*
                _strExtend = string.Format("pReport={0}&pCompNo={1}&pFDate={2}&pShift={3}&pYearMth={4}&pAgentCodeIns={5}&pLineGrp={6}&pCompLst={7}&pCommRateLst={8}&pMode={9}&pUpdBy={10}&pWatermark=COPY&" +
                                           "pSettleTranNo={11}&pPaidAtMacau={12}&pHKDFxRate={13}&pGlobalPointFxRate={14}",
                                            strReportName, 0, Utils.DateTimeToString(LoginInfo.wInputDate),
                                            LoginInfo.wInputShift, _data.wYearMth, _data.wAgentCodeIn,
                                            LoginInfo.wLineGrp, "", "", "P", _data.wPaidBy, _data.wSettleTranNo,
                                            "N", 0, 0);
                 */
                _strExtend = string.Format("pReport={0}&pYearMth={1}&pLineGrp={2}&pSettleTranNo={3}&pLocationGrp={4}&pUpdBy={5}&pWatermark=COPY&pIsConfirm=Y&pLangCode={6}",
                                         strReportName, _data.wYearMth, LoginInfo.wLineGrp, _data.wSettleTranNo, LoginInfo.wCompLocationGrp, _data.wPaidBy, LoginInfo.wPrintoutLang);
                Call_ActiveReport(_strExtend, base.FunctionCd);
            }
        }

        #region 打印PDF
        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await __repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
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
        #endregion 打印PDF

        private void OnCancelCommand(object pData) {
            if (pData != null) {
                IsBusy = true;
                GetSettleTranInstantResult _data = pData as GetSettleTranInstantResult;
                if (_data.wIsRunMonthEnd == 1) {
                    ShowMessage(DialogType.Information, Lang.txtSettlementExists);
                    return;
                }
                // By Lego
                // Skip Check , 如客人即出了7月份, 但在8月份某種原因需要取消, 如那又未做7月份月結(Confirm) e.g. 8月3日才做
                /*
                if (_data.wLastCompShiftYearMth != _data.wYearMth) {
                    ShowMessage(DialogType.Information, Lang.txtCannotVoid);
                    return;
                }
                */

                __rtnResult = _data;
                CreatePopup(typeof(SettleRemarkDtlView), "SettleTranInstantLst",
                       new SettleRemarkMessage {
                           bActionType = ActionType.DELETE,
                           bData = _data,
                           bFunctionCd = this.FunctionCd,
                           AgentName = _data.wAgentCName,
                           AgentCodeIn = _data.wAgentCodeIn,
                           Remark = (!String.IsNullOrEmpty(_data.wRemarkCancel)) ? _data.wRemarkCancel : String.Empty,
                           UpdByUserRid = LoginInfo.wUserRid ?? 0
                       }, true, ActionType.DELETE);
            }

        }

        private void OnPreviewCommand(object pData) {
            if (pData != null) {
                GetSettleTranInstantResult _data = pData as GetSettleTranInstantResult;
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;
                string strExtend;
                string strReportName;
                long? sUpdBy;
                strExtend = "";
                if (_data.wInstantVersion == "V2") {
                    strReportName = "rSettleTranInstantV2";
                    if (_data.wPaidBy.ToString() == "")
                        sUpdBy = LoginInfo.wUserRid;
                    else
                        sUpdBy = _data.wPaidBy;
                } else if (_data.wInstantVersion == "V3") {
                    strReportName = "rSettleTranInstantV3";

                    if (_data.wPaidBy.ToString() == "")
                        sUpdBy = LoginInfo.wUserRid;
                    else
                        sUpdBy = _data.wPaidBy;
                } else {
                    strReportName = "rSettleTranInstant";
                    if (_data.wPaidBy.ToString() == "")
                        sUpdBy = LoginInfo.wUserRid;
                    else
                        sUpdBy = _data.wPaidBy;
                    if (_data.wCompLocationGrp != "mac01")
                        strReportName += "_Foregin";
                }

                /*
                strExtend = string.Format("pReport={0}&pCompNo={1}&pFDate={2}&pShift={3}&pYearMth={4}&pAgentCodeIns={5}&pLineGrp={6}&pCompLst={7}&pCommRateLst={8}&pMode={9}&pUpdBy={10}&" +
                                          "pWatermark=PREVIEW&pSettleTranNo={11}&pPaidAtMacau={12}&pHKDFxRate={13}&pGlobalPointFxRate={14}",
                                          strReportName, 0, Utils.DateTimeToString(LoginInfo.wInputDate),
                                          LoginInfo.wInputShift, _data.wYearMth, _data.wAgentCodeIn,
                                          LoginInfo.wLineGrp, "", "", "P", sUpdBy, _data.wSettleTranNo,
                                          "N", 0, 0);
                */
                strExtend = string.Format("pReport={0}&pYearMth={1}&pLineGrp={2}&pSettleTranNo={3}&pLocationGrp={4}&pUpdBy={5}&pWatermark=PREVIEW&pIsConfirm=Y&pLangCode={6}",
                                          strReportName, _data.wYearMth, LoginInfo.wLineGrp, _data.wSettleTranNo, LoginInfo.wCompLocationGrp, sUpdBy, LoginInfo.wPrintoutLang);
                Call_ActiveReport(strExtend, base.FunctionCd);
            }
        }

        private void OnViewRollDtlCommand(object pData) {
            if (pData != null) {
                GetSettleTranInstantResult _data = pData as GetSettleTranInstantResult;
                GetSettleInstantRollingDtlRp _rollDtl = __repository.GetSettleInstantRollingDtl(new GetSettleInstantRollingDtlRt() {
                    pLineGrp = "",
                    pSettleTranNo = _data.wSettleTranNo
                });
                if (_rollDtl != null && _rollDtl.wLst.Count() > 0) {
                    CreatePopup(typeof(Settlement.View.Popup.PopupSettleListView),
                                "",
                                new ModelBase() { bData = _rollDtl, bMsg = "RollingDtl" },
                                true,
                                ActionType.NONE);
                }
            }
        }


        //private async void OnRecByCNameCommand(object pData) {
        //    if (pData != null) {
        //        GetSettleTranInstantResult _data = pData as GetSettleTranInstantResult;
        //        long? _customerRid = _data.wCustomerRid;
        //        GetCustomerForSTRt _rt = new GetCustomerForSTRt() { pCustomerRid = _data.wCustomerRid ?? 0 };
        //        GetCustomerForSTRp _u = await __repository.GetCustomerForST(_rt);
        //        if (_u.wRecordCount > 0 && _u.wByteFileLst != null) {
        //            var _customer = _u.wLst.FirstOrDefault();
        //            if (_customer != null) {
        //                CreatePopup(typeof(UcPhotoEnlargeView), "", new UploadFileModel() {
        //                    wRefRID = _customer.RowID.ToString(),
        //                    //wDesc = __docResult.wDesc,
        //                    //wFile = docResult.wDocName + docResult.wDocExt,
        //                    RowID = _customer.RowID,
        //                    wStatus = _customer.wStatus,
        //                    //wCategory = _customer.wCategory,
        //                    wByteFile = _u.wByteFileLst[0],
        //                    //wFileExt = __docResult.wDocExt,
        //                    //wFileName = __docResult.wDocName
        //                }, true, ActionType.EDIT);
        //            }
        //        }
        //    }
        //}

        private async void ConfirmPrint(long? pUserRid, string pSettleTranNo, ModelBase pData) {
            SetUpdateInstantConfirmPrintOutRt _rt = new SetUpdateInstantConfirmPrintOutRt() {
                pCompNo = LoginInfo.wCompNo,
                pDate = LoginInfo.wInputDate,
                pShift = LoginInfo.wInputShift,
                pSettleTranNo = pSettleTranNo,
                pUpdBy = pUserRid,
            };
            SetUpdateInstantConfirmPrintOutRp _u = await __repository.SetUpdateInstantConfirmPrintOut(_rt);
            if (_u.wLst.Count() > 0) {
                if (_u.wLst.FirstOrDefault().wRtnStatus == "OK") {
                    // ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    GetSettleTranInstantResult _data = pData.bData as GetSettleTranInstantResult;
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Lang.wSalt;
                    string _strExtend;
                    string strReportName;
                    _strExtend = "";
                    strReportName = "rSettleTranInstant";
                    if (_data.wCompLocationGrp != "mac01")
                        strReportName += "_Foregin";

                    _strExtend = string.Format("pReport={0}&pYearMth={1}&pLineGrp={2}&pSettleTranNo={3}&pLocationGrp={4}&pUpdBy={5}&pIsConfirm=Y",
                                             strReportName, _data.wYearMth, LoginInfo.wLineGrp, _data.wSettleTranNo, LoginInfo.wCompLocationGrp, pUserRid);
                    Call_ActiveReport(_strExtend, base.FunctionCd);
                    LoadData();
                }
            } else
                ShowMessage(DialogType.Information, Lang.txtProcessFailed);

            IsBusy = false;
        }
        private async void DeleteData(GetSettleTranInstantResult pData) {
            //GetSettleInstantInfoRt _rt = new GetSettleInstantInfoRt() {          
            //spqGetSettleInstantInfoRt _rt = new spqGetSettleInstantInfoRt() {
            SetSettleInstantRt _rt = new SetSettleInstantRt() {
                pCompNo = LoginInfo.wCompNo,
                pDate = LoginInfo.wInputDate,
                pShift = LoginInfo.wInputShift,
                pYearMth = LoginInfo.wYearMth,
                pAgentCodeIn = pData.wAgentCodeIn,
                pLineGrp = pData.wLineGrp,
                pCompLst = "",
                pCommRateLst = "",
                pShowType = "D",
                pCreateRec = "N",
                pMode = "X",
                pSettleTranNo = pData.wSettleTranNo,
                pUpdBy = __updByUserRID,
                pDeductExpOpt = 9,
                pInstantCardCodeIn = "",
                pPaidAtMacau = "N",
                pCommToHKDFxRate = 0,
                pLocationGrp = pData.wLineGrp,
                pGlobalPointFxRate = 0,
                pCurrLst = null,
                pCustomerRid = 0,
                pRemark = __remarkCancel,
                pSettleType = string.Empty,
                pDrinkRateLst = string.Empty,
                pPlayTypeCardLst = null,
                pCompCurrencyLst = null,
                pCommRateMILst = "",
            };
            //GetSettleInstantInfoRp _u = await __repository.GetSettleInstantInfo(_rt);
            SetSettleInstantRp _u = await __repository.SetSettleInstant(_rt);
            if (_u.wRecordCount > 0) {
                if (_u.wLst.FirstOrDefault().wRtnStatus == "OK") {
                    ShowMessage(DialogType.Information, Lang.txtFinished);

                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    //_smsModel.wAgentCodeIn = _data.wAgentCodeIn;
                    _smsModel.pSettleTranNo = pData.wSettleTranNo;
                    _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    //.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);

                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, _u.wLst.FirstOrDefault().wRtnStatus);
                    IsBusy = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.txtProcessFailed);
                IsBusy = false;
            }
        }
        private async void DeleteDataV2(GetSettleTranInstantResult pData) {
            //GetSettleInstantInfoRt _rt = new GetSettleInstantInfoRt() {          
            //spqGetSettleInstantInfoRt _rt = new spqGetSettleInstantInfoRt() {
            SetSettleInstantV2Rt _rt = new SetSettleInstantV2Rt() {
                pCompNo = LoginInfo.wCompNo,
                pDate = LoginInfo.wInputDate,
                pShift = LoginInfo.wInputShift,
                pYearMth = LoginInfo.wYearMth,
                pAgentCodeIn = pData.wAgentCodeIn,
                pLineGrp = pData.wLineGrp,
                pCompLst = "",
                pCommRateLst = "",
                pShowType = "D",
                pCreateRec = "N",
                pMode = "X",
                pSettleTranNo = pData.wSettleTranNo,
                pUpdBy = __updByUserRID,
                pDeductExpOpt = 9,
                pInstantCardCodeIn = "",
                pPaidAtMacau = "N",
                pCommToHKDFxRate = 0,
                pLocationGrp = pData.wLineGrp,
                pGlobalPointFxRate = 0,
                pCurrLst = null,
                pCustomerRid = 0,
                pRemark = __remarkCancel,
                pSettleType = string.Empty,
                pDrinkRateLst = string.Empty,
                pPlayTypeCardLst = null,
                pCompCurrencyLst = null,
                pCommRateMILst = "",
                pAuthBy = __authByUserRID,
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pCounter = "1"
            };
            //GetSettleInstantInfoRp _u = await __repository.GetSettleInstantInfo(_rt);
            SetSettleInstantV2Rp _u = await __repository.SetSettleInstantV2(_rt);
            if (_u.wRecordCount > 0) {
                if (_u.wLst.FirstOrDefault().wRtnStatus == "OK") {
                    ShowMessage(DialogType.Information, Lang.txtFinished);

                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    //_smsModel.wAgentCodeIn = _data.wAgentCodeIn;
                    _smsModel.pSettleTranNo = pData.wSettleTranNo;
                    _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    //.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);

                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, _u.wLst.FirstOrDefault().wRtnStatus);
                    IsBusy = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.txtProcessFailed);
                IsBusy = false;
            }
        }

        private async void DeleteDataV3(GetSettleTranInstantResult pData) {
            //GetSettleInstantInfoRt _rt = new GetSettleInstantInfoRt() {          
            //spqGetSettleInstantInfoRt _rt = new spqGetSettleInstantInfoRt() {
            SetSettleInstantV3Rt _rt = new SetSettleInstantV3Rt() {
                pCompNo = LoginInfo.wCompNo,
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pDate = LoginInfo.wInputDate,
                pShift = LoginInfo.wInputShift,
                pYearMth = LoginInfo.wYearMth,
                pAgentCodeIn = pData.wAgentCodeIn,
                pLineGrp = pData.wLineGrp,
                pShowType = "D",
                pCreateRec = "N",
                pMode = "X",
                pSettleTranNo = pData.wSettleTranNo,
                pUpdBy = __updByUserRID,
                pDeductExpOpt = 9,
                pInstantCardCodeIn = "",
                pLocationGrp = pData.wCompLocationGrp,
                pGlobalPointFxRate = 0,
                pCustomerRid = 0,
                pAuthBy = __authByUserRID,
                pCounter = "1",
                pRemark = __remarkCancel,
                pSettleType = string.Empty,
                pHavePoint = "",
                pCurrLst = null,
                pCommLst = null,
                pGuid = ""
            };
            //GetSettleInstantInfoRp _u = await __repository.GetSettleInstantInfo(_rt);
            SetSettleInstantV3Rp _u = await __repository.SetSettleInstantV3(_rt);
            if (_u.wRecordCount > 0) {
                if (_u.wLst.FirstOrDefault().wRtnStatus == "OK") {
                    ShowMessage(DialogType.Information, Lang.txtFinished);

                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    //_smsModel.wAgentCodeIn = _data.wAgentCodeIn;
                    _smsModel.pSettleTranNo = pData.wSettleTranNo;
                    _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    //.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);

                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, _u.wLst.FirstOrDefault().wRtnStatus);
                    IsBusy = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.txtProcessFailed);
                IsBusy = false;
            }
        }

        private void SaveData(GetSettleTranInstantResult pRecord) {

        }

        private enum PageActionType {
            Print,
            Delete
        }

        private void OnEditRollingCentre(object pObject) {

            GetSettleTranInstantResult rst = (GetSettleTranInstantResult)pObject;

            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL
                   , new ModelBase() {
                       bActionType = ActionType.EDIT
                                       , bAgentCodeIn = rst.wAgentCodeIn
                                       , bGuid = rst.wBatchGuid
                                       , bRefNo = rst.wATARefNo
                   }, ActionType.EDIT);

        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "月結 - 即出佣金紀錄 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.SETTLETRANINSTANTLST, bType = "ShowNameColumn" }, ViewModelCode.SETTLETRANINSTANTLST);

                SearchStr = "";

            }
        }

        private void OnShowRecNameColumnCommand() {

            if (!VisRecNameColumn) {

                SearchStr = "月結 - 即出佣金紀錄 - 出佣人";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.SETTLETRANINSTANTLST, bType = "ShowRecNameColumn" }, ViewModelCode.SETTLETRANINSTANTLST);

                SearchStr = "";

            }
        }
        #endregion private functions
    }
}
