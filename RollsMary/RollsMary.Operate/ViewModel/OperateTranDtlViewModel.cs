using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Operate.View.Popup;
using RollsMary.Operate.View.UserControls;
using RollsMary.Operate.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Operate;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運記錄
    /// </summary>
    public class OperateTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            if (_UcAgentVM != null) {
                _UcAgentVM.Cleanup();
                _UcAgentVM = null;
            }

            if (_UcAgentIntroducerVM != null) {
                _UcAgentIntroducerVM.Cleanup();
                _UcAgentIntroducerVM = null;
            }
            if (_UcCustomerVM != null) {
                _UcCustomerVM.Cleanup();
                _UcCustomerVM = null;
            }

            if (_UcGameSiteVM != null) {
                _UcGameSiteVM.Cleanup();
                _UcGameSiteVM = null;
            }


            if (_UcOpPhotoVM != null) {
                _UcOpPhotoVM.Cleanup();
                _UcOpPhotoVM = null;
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateTranDtlViewModel>(TypeKey);
        }

        #region private properties

        OperateDbRepository __repositoryDb;
        //從OperateTranLstViewModel傳過來的,
        private ActionType __origPageActionType;

        //bool __Continue = false;
        decimal __tmpCapitalFixRate = 0;
        decimal __tmpCustFixRate = 0;
        decimal __tmpAmountF = 0;
        string __oldOperateStatus = "";
        int __gameSeq = 0;
        private string __isOperateSettle = "N";
        private string __preStatusOperate = "";
        private string __statusOperate = "";
        private bool __isHavePlaceStaff = false;//用於判斷是否需要到場面確認，修改佔成的時候需要， true需要，false不需要
        private string __orgOpenAmountStr = "";//最開始進入界面的開工金額，為了方便自動生成開工金額 R#31279 2017-05-08
        private bool __isModifyOpenAmountStr = false;//是否修改了開工金額
        private string __orgStatusPlace = "";//最開始的場面狀態，為了開工金額的判斷
        private bool __isFirstLoad = false;//第一次加載場地的時候不用重新Set佣金率  2017-08-23 R#36623
        #endregion

        #region Constructor
        public OperateTranDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATETRANDTL;
            ModuleTitle = Lang.typeOPERATETRANDTL_Core;
            SetDtlTitleName(Lang.typeOPERATETRANDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            __origPageActionType = PageActionType;
            TxtOutsideOperate = Lang.txtOutsideOperate;
            RegisterMessage();
            LoadLookUpByTypeLst();
            // LoadGameSiteLst(); //Task #35270  OP#4531營運相片FILTER  3.	營運單上"場地" 需要像"客人名稱" 一樣可以SEARCH 的功能 (用UcOpGameSiteView代替)20170725
            SetCompControlVisibility();
            LoadData(true);
            GameSiteRegisterMessage();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (OperateTranCompLst != null && OperateTranCompLst.Count > 0) {
                foreach (var item in OperateTranCompLst) {
                    item.wRatio = item.wRatioWithNull ?? 0;
                }
            }
            OperateTranDtl.wCurSectionRolling = OperateTranDtl.wCurSectionRolling ?? 0;//2017-04-17 用回當前局的
            if (string.IsNullOrEmpty(_UcAgentIntroducerVM.wAgentCodeIn) || (OperateTranDtl.wAmount == 0 && (TxtCurSectionOrgCapital ?? 0) == 0 && ((TxtAddSpecialCapital ?? 0) == 0)) ||
               string.IsNullOrEmpty(OperateTranDtl.wCapitalCurrCode) || OperateTranDtl.wCapitalFxRate == 0 || (OperateTranDtl.wAmount != 0 && (TxtCurSectionOrgCapital ?? 0) == 0) || string.IsNullOrEmpty(OperateTranDtl.wPlayType)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.wIntroducer + "," + Lang.txtSettleAmount + "," + Lang.wCapital + "," + Lang.txtCapitalCurrCode + "," + Lang.global_txtCurrRateProduct + "," + Lang.global_txtBettingMethod);//戶口不須必填
                return false;
            } else if ((string.IsNullOrEmpty(OperateTranDtl.wGameSite) && string.IsNullOrEmpty(OperateTranDtl.wNewGameSite)) || UcGameSiteVM.GameSiteData.wTitleField != UcGameSiteVM.wTitleField) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoOperateMissingSite);
                return false;
            } else if (OperateTranDtl.wMutiplyPercentage <= 0 && OperateTranDtl.wStatusOperate != "1") {//設定中可不用先入佔成公司，即設定中可以不填拖數
                ShowMessage(DialogType.Caution, Lang.global_msgErrMultiplyNeedLargerThanZero);
                return false;
            } else if (PercentageTotalVal > OperateTranDtl.wMutiplyPercentage) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrOccupiedRatioLargerThanMultiply);
                return false;
            } else if (OperateTranDtl.wCommType == "6" && string.IsNullOrEmpty(OperateTranDtl.wCommDay.ToString())) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + Lang.txtReturnDay);
                return false;
            } else if (PercentageTotalVal != OperateTranDtl.wMutiplyPercentage) {
                //拖數與佔成總數不一
                //無Tick APP派貨
                string[] _status = { "2", "5", "6", "7" };
                //Tick APP派貨, 但 狀態設為 要求開場, 加彩, 離場
                if ((_status.Contains(OperateTranDtl.wStatusOperate))) {
                    if (OperateTranDtl.wStatusOperate == "2" && !((OperateTranDtl.wIsAllowSubmitRatio ?? 'N') == 'Y')) {
                        OnAddRatioCommand();
                        IsEnableIsAllowSubmitRatio = false;
                        IsEnableCbStatusOpearate = false;
                        IsEnableLbOpeTranComp = true;
                    }
                    ShowMessage(DialogType.Caution, Lang.global_msgErrOperateWrongRatio);
                    return false;
                }
            } else {
                foreach (var item in OperateTranDtlPhotoLst) {
                    if (string.IsNullOrEmpty(item.wTableName) || item.wGameSet == 0) {
                        ShowMessage(DialogType.Caution, Lang.global_msgEmptyGameSetOrTableName);
                        return false;
                    }
                }
            }

            //OperateTranDtl.wLastSectionRolling == 0 &&  @2017-3-9 Fix 19.	如改成數後沒有轉碼, 直接離場, 入0儲存不了
            if ((OperateTranDtl.wCurSectionRollingWithNull == null || TxtCurSectionWinLoss == null) && OperateTranDtl.wStatusOperate == "6") {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsInputSettleRollingAndWinLossAmt);
                return false;
            }

            //2020-02-19黑色的場地WinLoss<0的時候，Rolling可以為0，新玩法來的，用現金交易交收
            if (UcGameSiteVM.GameSiteData.wHaveStaffField == 1 && OperateTranDtl.wStatusOperate == "6" && TxtCurSectionWinLoss < 0 && OperateTranDtl.wCurSectionRolling < Math.Abs(TxtCurSectionWinLoss ?? 0) && !Regex.Split(SysInfo.GetLoginInfoSysParam("OP_ROLLAMT_LOSSAMT_NOT_CHECK_COMPANY", ""), @"\D+").ToList().Contains(OperateTranDtl.wGameSite)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRollAmtCantLessThanlossAmt);
                return false;
            }

            if (OperateTranDtl.wStatusOperate == "7" && !CheckOpSectionTemp()) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrNeedMotifyRatio);
                return false;
            }
            //Task #37422 黑名單客人不能開新營運數(營運單)
            if (OperateTranDtl.RowID == 0 && UcCustomerVM.CustomerDataFullLst != null && UcCustomerVM.CustomerDataFullLst.Where(r => r.RowID == UcCustomerVM.wCustomerRID).Select(s => s.wIsBlackList).FirstOrDefault() == 'Y') {
                ShowMessage(DialogType.Caution, Lang.txtCustInBlackListGetOrderErrorInfo);
                return false;
            }

            //Task #41337 (Story #41334) OP#15163 Feature 營運客人黑名單 （Phase 2） 關聯的Mapping客人,如果有黑名單,則提醒
            if (OperateTranDtl.RowID == 0 && UcCustomerVM.BlackCustomerMappingData != null && UcCustomerVM.BlackCustomerMappingData.RowID > 0) {
                string _agentInfo = string.Empty;
                string _custInfo = string.Empty;
                if (UcCustomerVM.BlackCustomerMappingData.wIsBlackList == 'Y') {
                    _agentInfo = UcCustomerVM.BlackCustomerMappingData.wAgentCode_Display + " " + UcCustomerVM.BlackCustomerMappingData.wAgentCName;
                    _custInfo = UcCustomerVM.BlackCustomerMappingData.wCustCName;
                } else if (UcCustomerVM.BlackCustomerMappingData.wMappingIsBlackList == 'Y') {
                    _agentInfo = UcCustomerVM.BlackCustomerMappingData.wMappingAgentCode_Display + " " + UcCustomerVM.BlackCustomerMappingData.wMappingAgentCName;
                    _custInfo = UcCustomerVM.BlackCustomerMappingData.wMappingCustCName;
                }

                ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoSimilarCustBlackList, UcCustomerVM.wCustCName, _agentInfo, _custInfo));
                return false;
            }

            if (OperateTranDtl != null && OperateTranDtl.wCommType == "7") {
                Regex _bPlayCommStr = new Regex("^[0-9]+$");
                if (!_bPlayCommStr.IsMatch(_OperateTranDtl.wBPlayCommStr)) {
                    ShowMessage(DialogType.Warning, Lang.msgBPlayCommStr);
                    return false;
                }
            }

            #region 檢查跟單員工
            string __compExclude = SysInfo.GetLoginInfoSysParam("COMP_EXCLUDE_FOLLOWER", "");
            string[] __compExcludeCompNo = __compExclude.Split(',').Select(x => x).ToArray();
            string IsCheckFollower = SysInfo.GetLoginInfoSysParam("IS_CHECK_OPERATE_FOLLOWER", "");

            if (IsCheckFollower == "Y" && !__compExcludeCompNo.Contains(LoginInfo.wCompNo.ToString())) {
                LoadFollowStaffData();

                //檢查待跟單員工所在場地組別是否與場地一致
                if (FollowStaffLst != null && FollowStaffLst.Where(s => s.wStatus == 'P').Count() > 0 && !__IsFollowStaffInGrp) {
                    ShowMessage(DialogType.Information, Lang.global_msgFollowStaffNotInGrp);
                    return false;
                }

                #region 要求離場時檢查跟單員工
                if (OperateTranDtl.wStatusOperate == "6") {

                    bool isFollowStaffPending = false;
                    bool followStaffRtn = false;
                    if (FollowStaffLst != null) {
                        if (FollowStaffLst.Where(s => s.wStatus == 'O' || s.wStatus == 'C').Count() > 0) {
                            followStaffRtn = true;
                        }
                        if (FollowStaffLst.Where(s => s.wStatus == 'P').Count() > 0) {
                            isFollowStaffPending = true;
                        }
                    }

                    if (!followStaffRtn) {
                        ShowMessage(DialogType.Information, Lang.global_txtNoFollowStaff);
                        return false;
                    }

                    // Task #25465 營運跟單員工View, ViewModel等 改為自動確認跟單員工
                    if (isFollowStaffPending) {
                        ShowMessage(DialogType.Information, Lang.txtSettleSetNotConfirm + Lang.wPendFollowStaff);
                        return false;
                    }

                }

            }
            //Task #25465 營運跟單員工View, ViewModel等 改為自動確認跟單員工
            //if (isFollowStaffPending) {
            //    ShowMessage(DialogType.Information, Lang.txtSettleSetNotConfirm + Lang.wPendFollowStaff);
            //    return false;
            //}



            #endregion
            #endregion

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_PrintCommand() {
            base.Run_PrintCommand();
            if (OperateTranDtl != null && OperateTranDtl.wSpecialIOUTranRefNoList.Count() > 0) {
                List<long> rowID = OperateTranDtl.wSpecialIOUTranRefNoList.ToList();
                Print(rowID);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }


        }

        public override void Run_SMSCommand() {
            OpenPopupSMSResend();
            base.Run_SMSCommand();
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                switch (pFunctionCd) {
                    case ViewModelCode.OPERATESETTLE:
                        Run_CloseCommand(PopupResultType.Success);
                        break;

                }
            }


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion

        #region ICommands
        private ICommand _RouteListCommand;
        public ICommand RouteListCommand {
            get {
                if (_RouteListCommand == null) {
                    _RouteListCommand = new RelayCommand(OnRouteList);
                }
                return _RouteListCommand;
            }
        }

        private ICommand _ShowSecondCurrCommand;
        public ICommand ShowSecondCurrCommand {
            get {
                if (_ShowSecondCurrCommand == null) {
                    _ShowSecondCurrCommand = new RelayCommand(() => OnShowSecondCurrCommand());
                }
                return _ShowSecondCurrCommand;
            }
        }

        private ICommand _AddRatioCommand;
        public ICommand AddRatioCommand {
            get {
                if (_AddRatioCommand == null) {
                    _AddRatioCommand = new RelayCommand(OnAddRatioCommand);
                }
                return _AddRatioCommand;
            }
        }

        //private ICommand _GameStartSMSCommand;
        //public ICommand GameStartSMSCommand {
        //    get {
        //        if (_GameStartSMSCommand == null) {
        //            _GameStartSMSCommand = new RelayCommand(() => OnGameStartSMSCommand());
        //        }
        //        return _GameStartSMSCommand;
        //    }
        //}

        //private ICommand _GameEndCommand;
        //public ICommand GameEndCommand {
        //    get {
        //        if (_GameEndCommand == null) {
        //            _GameEndCommand = new RelayCommand(() => OnGameEndCommand());
        //        }
        //        return _GameEndCommand;
        //    }
        //}

        //private ICommand _GameAddCapitalSMSCommand;
        //public ICommand GameAddCapitalSMSCommand {
        //    get {
        //        if (_GameAddCapitalSMSCommand == null) {
        //            _GameAddCapitalSMSCommand = new RelayCommand(() => OnGameAddCapitalSMSCommand());
        //        }
        //        return _GameAddCapitalSMSCommand;
        //    }
        //}

        //private ICommand _GameExitSMSCommand;
        //public ICommand GameExitSMSCommand {
        //    get {
        //        if (_GameExitSMSCommand == null) {
        //            _GameExitSMSCommand = new RelayCommand(() => OnGameExitSMSCommand());
        //        }
        //        return _GameExitSMSCommand;
        //    }
        //}

        private ICommand _GameSettleCommand;
        public ICommand GameSettleCommand {
            get {
                if (_GameSettleCommand == null) {
                    _GameSettleCommand = new RelayCommand(OnGameSettleCommand);
                }
                return _GameSettleCommand;
            }
        }

        //private ICommand _UploadPhotoCommand;
        //public ICommand UploadPhotoCommand {
        //    get {
        //        if (_UploadPhotoCommand == null) {
        //            _UploadPhotoCommand = new RelayCommand(OnUploadPhotoCommand);
        //        }
        //        return _UploadPhotoCommand;
        //    }
        //}

        //private ICommand _DelPhotoCommand;
        //public ICommand DelPhotoCommand {
        //    get {
        //        if (_DelPhotoCommand == null) {
        //            _DelPhotoCommand = new RelayCommand<GetOperateTranDtlPhotoLstResult>((param) => OnDeletePhoto(param));
        //        }
        //        return _DelPhotoCommand;
        //    }
        //}

        private ICommand _AddRecordCommand;
        public ICommand AddRecordCommand {
            get {
                if (_AddRecordCommand == null) {
                    _AddRecordCommand = new RelayCommand(OnAddRecordCommand);
                }
                return _AddRecordCommand;
            }
        }

        private ICommand _DelCustHisCommand;
        public ICommand DelCustHisCommand {
            get {
                if (_DelCustHisCommand == null) {
                    _DelCustHisCommand = new RelayCommand<GetOperateTranCustHisLstResult>((param) => OnDeleteCustHis(param));
                }
                return _DelCustHisCommand;
            }
        }

        //Task #35270  OP#4531營運相片FILTER  3.	營運單上"場地" 需要像"客人名稱" 一樣可以SEARCH 的功能 (用UcOpGameSiteView代替)20170725
        //private ICommand _CompSiteSelectionChangedCommand;
        //public ICommand CompSiteSelectionChangedCommand {
        //    get {
        //        if (_CompSiteSelectionChangedCommand == null) {
        //            _CompSiteSelectionChangedCommand = new RelayCommand<object>((param) => OnCompSiteSelectionChangedData(param));
        //        }
        //        return _CompSiteSelectionChangedCommand;
        //    }
        //}

        private ICommand _AdminActionCommand;
        public ICommand AdminActionCommand {
            get {
                if (_AdminActionCommand == null) {
                    _AdminActionCommand = new RelayCommand(() => OnAdminActionCommand());
                }
                return _AdminActionCommand;
            }
        }

        private ICommand _TextLostfocusCommand;
        public ICommand TextLostFocusCommand {
            get {
                if (_TextLostfocusCommand == null) {
                    _TextLostfocusCommand = new RelayCommand(OnTextLostFocusCommand);
                }
                return _TextLostfocusCommand;
            }
        }

        private ICommand _ItemAddCommand;
        public ICommand ItemAddCommand {
            get {
                if (_ItemAddCommand == null) {
                    _ItemAddCommand = new RelayCommand(OnItemAddCommand);
                }
                return _ItemAddCommand;
            }
        }


        //private ICommand _FxRateLostFocusCommand;
        //public ICommand FxRateLostFocusCommand {
        //    get {
        //        if (_FxRateLostFocusCommand == null) {
        //            _FxRateLostFocusCommand = new RelayCommand(OnFxRateLostFocusCommand);
        //        }
        //        return _FxRateLostFocusCommand;
        //    }
        //}

        //private ICommand _AmountCapitalLostFocusCommand;
        //public ICommand AmountCapitalLostFocusCommand {
        //    get {
        //        if (_AmountCapitalLostFocusCommand == null) {
        //            _AmountCapitalLostFocusCommand = new RelayCommand(OnAmountCapitalLostFocusCommand);
        //        }
        //        return _AmountCapitalLostFocusCommand;
        //    }
        //}

        private ICommand _NumWinLoseAndRollingLostFocusCommmand;
        public ICommand NumWinLoseAndRollingLostFocusCommmand {
            get {
                if (_NumWinLoseAndRollingLostFocusCommmand == null) {
                    _NumWinLoseAndRollingLostFocusCommmand = new RelayCommand(OnNumWinLoseAndRollingLostFocusCommmand);
                }
                return _NumWinLoseAndRollingLostFocusCommmand;
            }
        }

        private ICommand _SearchAndAddCommand;
        public ICommand SearchAndAddCommand {
            get {
                if (_SearchAndAddCommand == null) {
                    _SearchAndAddCommand = new RelayCommand(OnSearchAndAddCommand);
                }
                return _SearchAndAddCommand;
            }
        }

        private ICommand _ItemRemoveCommand;
        public ICommand ItemRemoveCommand {
            get {
                if (_ItemRemoveCommand == null) {
                    _ItemRemoveCommand = new RelayCommand<GetOperateTranDtlPhotoLstResult>(OnItemRemoveCommand);
                }
                return _ItemRemoveCommand;
            }
        }


        private ICommand __followStaffCommand;

        public ICommand FollowStaffCommand {
            get {
                if (__followStaffCommand == null)
                    __followStaffCommand = new RelayCommand<object>((param) => OnFollowStaffCommand(param));
                return __followStaffCommand;
            }
        }

        private ICommand __FaceProcessCommand;
        public ICommand FaceProcessCommand {
            get {
                if (__FaceProcessCommand == null)
                    __FaceProcessCommand = new RelayCommand<object>((param) => OnFaceProcessCommand(param));
                return __FaceProcessCommand;
            }
        }

        private ICommand _SectionRatioCommand;
        public ICommand SectionRatioCommand {
            get {
                if (_SectionRatioCommand == null) {
                    _SectionRatioCommand = new RelayCommand<object>((param) => OnSectionRatioCommand(param));
                }
                return _SectionRatioCommand;
            }
        }

        private ICommand __ShowDtl_Command;

        public ICommand ShowDtl_Command {
            get {
                if (__ShowDtl_Command == null)
                    __ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
                return __ShowDtl_Command;
            }
        }

        private ICommand _AddOperateTableHisCommand;
        public ICommand AddOperateTableHisCommand {
            get {
                if (_AddOperateTableHisCommand == null) {
                    _AddOperateTableHisCommand = new RelayCommand(OnAddOperateTableHisCommand);
                }
                return _AddOperateTableHisCommand;
            }
        }

        private ICommand _EditOperateTableHisCommand;
        public ICommand EditOperateTableHisCommand {
            get {
                if (_EditOperateTableHisCommand == null) {
                    _EditOperateTableHisCommand = new RelayCommand<GetOperateTableHisListResult>(OnEditOperateTableHisCommand);
                }
                return _EditOperateTableHisCommand;
            }
        }

        private ICommand _BindOperateRefNoCommand;
        public ICommand BindOperateRefNoCommand {
            get {
                if (_BindOperateRefNoCommand == null) {
                    _BindOperateRefNoCommand = new RelayCommand(OnBindOperateRefNoCommand);
                }
                return _BindOperateRefNoCommand;
            }
        }

        private ICommand _CleanBindOperateRefNoCommand;
        public ICommand CleanBindOperateRefNoCommand {
            get {
                if (_CleanBindOperateRefNoCommand == null) {
                    _CleanBindOperateRefNoCommand = new RelayCommand(OnCleanBindOperateRefNoCommand);
                }
                return _CleanBindOperateRefNoCommand;
            }
        }
        //private ICommand _RefreshCommand;
        //public ICommand RefreshCommand {
        //    get {
        //        if (_RefreshCommand == null) {
        //            _RefreshCommand = new RelayCommand(OnRefreshCommand);
        //        }
        //        return _RefreshCommand;
        //    }
        //}
        #endregion

        #region Getter / Setter
        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = System.Windows.Visibility.Collapsed };
                    _UcAgentVM.IsShowAgentRemark = false;
                    _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
            set { Set(() => UcAgentVM, ref _UcAgentVM, value); }
        }

        private UcAgentViewModel _UcAgentIntroducerVM;
        public UcAgentViewModel UcAgentIntroducerVM {
            get {
                if (_UcAgentIntroducerVM == null) {
                    _UcAgentIntroducerVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = System.Windows.Visibility.Collapsed };
                    _UcAgentIntroducerVM.IsShowAgentRemark = false;
                    _UcAgentIntroducerVM.PropertyChanged += UcAgentIntroducerVM_PropertyChanged;
                    _UcAgentIntroducerVM.SearchAgentSummaryCommand = new RelayCommand(() => OnShowAgentRemarkCommand());
                }
                return _UcAgentIntroducerVM;
            }
            set { Set(() => UcAgentIntroducerVM, ref _UcAgentIntroducerVM, value); }
        }

        private UcOpCustomerViewModel _UcCustomerVM;
        public UcOpCustomerViewModel UcCustomerVM {
            get {
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcOpCustomerViewModel() { ShowUpload = false, IsPopImage = false };
                    _UcCustomerVM.wGroup = "OP";
                    _UcCustomerVM.IsShowCustomerNickName = true;
                    _UcCustomerVM.PropertyChanged -= _UcCustomerVM_PropertyChanged;
                    _UcCustomerVM.PropertyChanged += _UcCustomerVM_PropertyChanged;
                }
                return _UcCustomerVM;
            }
            set { Set(() => UcCustomerVM, ref _UcCustomerVM, value); }
        }

        private UcOpGameSiteViewModel _UcGameSiteVM;
        public UcOpGameSiteViewModel UcGameSiteVM {
            get {
                if (_UcGameSiteVM == null) {
                    _UcGameSiteVM = new UcOpGameSiteViewModel() { ShowUpload = false, IsPopImage = false };
                }
                return _UcGameSiteVM;
            }
            set { Set(() => UcGameSiteVM, ref _UcGameSiteVM, value); }
        }



        private UserControls.UcOpPhotoViewModel _UcOpPhotoVM;
        public UserControls.UcOpPhotoViewModel UcOpPhotoVM {
            get {
                if (_UcOpPhotoVM == null) {
                    _UcOpPhotoVM = new UserControls.UcOpPhotoViewModel(null, "OPERATETRANDTL", "EOPERATETRANDTL", OperateTranDtl.RowID, FileType.PHOTO.ToString());
                    _UcOpPhotoVM.borderThickness = 0;
                    _UcOpPhotoVM.isVisReadOnly = Visibility.Visible;
                    _UcOpPhotoVM.PropertyChanged += _UcPhotoVM_PropertyChanged;
                }
                return _UcOpPhotoVM;
            }
        }


        private bool _VisSecondCurr = false;
        public bool VisSecondCurr {
            get {
                return _VisSecondCurr;
            }
            set {
                Set(() => VisSecondCurr, ref _VisSecondCurr, value);
            }
        }

        private bool _isPhotoEdit = false;

        private Visibility _VisRefreshStatus = Visibility.Collapsed;
        public Visibility VisRefreshStatus {
            get {
                return _VisRefreshStatus;
            }
            set {
                Set(() => VisRefreshStatus, ref _VisRefreshStatus, value);
            }
        }

        private Visibility _VisCapitalTemp = Visibility.Collapsed;
        public Visibility VisCapitalTemp {
            get {
                return _VisCapitalTemp;
            }
            set {
                Set(() => VisCapitalTemp, ref _VisCapitalTemp, value);
            }
        }

        private Visibility _VisOutsideOperate = Visibility.Collapsed;
        public Visibility VisOutsideOperate {
            get {
                return _VisOutsideOperate;
            }
            set {
                Set(() => VisOutsideOperate, ref _VisOutsideOperate, value);
            }
        }

        private Visibility _VisChkIsBPlayCutOff = Visibility.Collapsed;
        public Visibility VisChkIsBPlayCutOff {
            get {
                return _VisChkIsBPlayCutOff;
            }
            set {
                Set(() => VisChkIsBPlayCutOff, ref _VisChkIsBPlayCutOff, value);
            }
        }

        private Visibility _VisOpenBalanceRemark = Visibility.Visible;
        public Visibility VisOpenBalanceRemark {
            get {

                return _VisOpenBalanceRemark;
            }
            set { Set(() => VisOpenBalanceRemark, ref _VisOpenBalanceRemark, value); }
        }

        private Visibility _VisSettleBorder = Visibility.Collapsed;
        public Visibility VisSettleBorder {
            get {

                return _VisSettleBorder;
            }
            set { Set(() => VisSettleBorder, ref _VisSettleBorder, value); }
        }

        private Visibility _VisSectionSettleBorder = Visibility.Collapsed;
        public Visibility VisSectionSettleBorder {
            get {

                return _VisSectionSettleBorder;
            }
            set { Set(() => VisSectionSettleBorder, ref _VisSectionSettleBorder, value); }
        }

        private Visibility _VisTotalSettleBorder = Visibility.Collapsed;
        public Visibility VisTotalSettleBorder {
            get {

                return _VisTotalSettleBorder;
            }
            set { Set(() => VisTotalSettleBorder, ref _VisTotalSettleBorder, value); }
        }

        private Visibility _VisTxtTempSettle = Visibility.Collapsed;
        public Visibility VisTxtTempSettle {
            get {

                return _VisTxtTempSettle;
            }
            set { Set(() => VisTxtTempSettle, ref _VisTxtTempSettle, value); }
        }

        private Visibility _VisCommDay = Visibility.Collapsed;
        public Visibility VisCommDay {
            get {
                return _VisCommDay;
            }
            set {
                Set(() => VisCommDay, ref _VisCommDay, value);
            }
        }

        private Visibility _VisComm = Visibility.Collapsed;
        public Visibility VisComm {
            get {
                return _VisComm;
            }
            set {
                Set(() => VisComm, ref _VisComm, value);
            }
        }

        private Visibility _VisAddSpecialCapital = Visibility.Collapsed;
        public Visibility VisAddSpecialCapital {
            get {
                return _VisAddSpecialCapital;
            }
            set {
                Set(() => VisAddSpecialCapital, ref _VisAddSpecialCapital, value);
            }
        }

        private Visibility __VisOperateCustPhotoDtl = Visibility.Visible;
        public Visibility VisOperateCustPhotoDtl {
            get { return __VisOperateCustPhotoDtl; }
            set { Set(() => VisOperateCustPhotoDtl, ref __VisOperateCustPhotoDtl, value); }
        }

        private Visibility __VisOpCustPhotoLbx = Visibility.Collapsed;
        public Visibility VisOpCustPhotoLbx {
            get { return __VisOpCustPhotoLbx; }
            set { Set(() => VisOpCustPhotoLbx, ref __VisOpCustPhotoLbx, value); }
        }

        private Visibility __VischkBlackList = Visibility.Collapsed;
        public Visibility VischkBlackList {
            get { return __VischkBlackList; }
            set { Set(() => VischkBlackList, ref __VischkBlackList, value); }
        }


        private bool _IsFaceProcessReadOnly = false;
        public bool IsFaceProcessReadOnly {
            get {

                return _IsFaceProcessReadOnly;
            }
            set { Set(() => IsFaceProcessReadOnly, ref _IsFaceProcessReadOnly, value); }
        }

        private bool __IsShowOpCustPhotoStatus = true;
        public bool IsShowOpCustPhotoStatus { get { return __IsShowOpCustPhotoStatus; } set { Set(() => IsShowOpCustPhotoStatus, ref __IsShowOpCustPhotoStatus, value); } }

        //Task #35270  OP#4531營運相片FILTER  3.	營運單上"場地" 需要像"客人名稱" 一樣可以SEARCH 的功能 (用UcOpGameSiteView代替)20170725
        //private ObservableCollection<OP_GetOperateGameSiteLstResult> _GameSiteLst;
        //public ObservableCollection<OP_GetOperateGameSiteLstResult> GameSiteLst {
        //    get {
        //        return _GameSiteLst;
        //    }
        //    set {
        //        Set(() => GameSiteLst, ref _GameSiteLst, value);
        //    }
        //}

        private ObservableCollection<GetLookUpByTypeLstResult> _LookUpByTypeLst;
        public ObservableCollection<GetLookUpByTypeLstResult> LookUpByTypeLst {
            get {
                return _LookUpByTypeLst;
            }
            set {
                Set(() => LookUpByTypeLst, ref _LookUpByTypeLst, value);
            }
        }

        private ObservableCollection<GetOperateTranDtlResult> _OperateTranDtlLst;
        public ObservableCollection<GetOperateTranDtlResult> OperateTranDtlLst {
            get {
                if (_OperateTranDtlLst == null)
                    _OperateTranDtlLst = new ObservableCollection<GetOperateTranDtlResult>();
                return _OperateTranDtlLst;
            }
            set {
                Set(() => OperateTranDtlLst, ref _OperateTranDtlLst, value);
            }
        }

        private ObservableCollection<Model.OpDocumentModel> _OperateCustPhotoDtlLst;
        /// <summary>
        /// 已上傳客人圖片
        /// </summary>
        public ObservableCollection<Model.OpDocumentModel> OperateCustPhotoDtlLst {
            get {
                return _OperateCustPhotoDtlLst;
            }
            set {
                Set(() => OperateCustPhotoDtlLst, ref _OperateCustPhotoDtlLst, value);
            }
        }


        private GetOperateTranDtlResult _OperateTranDtl;
        public GetOperateTranDtlResult OperateTranDtl {
            get {
                if (_OperateTranDtl == null)
                    _OperateTranDtl = new GetOperateTranDtlResult();
                return _OperateTranDtl;
            }
            set {
                Set(() => OperateTranDtl, ref _OperateTranDtl, value);
                if (OperateTranDtl != null) {
                    OperateTranDtl.PropertyChanged -= OperateTranDtl_PropertyChanged;
                    OperateTranDtl.PropertyChanged += OperateTranDtl_PropertyChanged;
                }
            }
        }

        private List<Share.Models.Option> _StatusOpearteSource;
        public List<Share.Models.Option> StatusOpearteSource {
            get {
                return _StatusOpearteSource;
            }
            set {
                Set(() => StatusOpearteSource, ref _StatusOpearteSource, value);
            }
        }

        private List<Share.Models.Option> _CommTypeOptLst;
        public List<Share.Models.Option> CommTypeOptLst {
            get {
                if (_CommTypeOptLst == null) {
                    _CommTypeOptLst = new List<Share.Models.Option>();
                }
                return _CommTypeOptLst;
            }
            set {
                Set(() => CommTypeOptLst, ref _CommTypeOptLst, value);
            }
        }

        private List<Share.Models.Option> _CommOptLst;
        public List<Share.Models.Option> CommOptLst {
            get {
                if (_CommOptLst == null) {
                    _CommOptLst = new List<Share.Models.Option>();
                }
                return _CommOptLst;
            }
            set {
                Set(() => CommOptLst, ref _CommOptLst, value);
            }
        }

        private GetOperateTranLstResult _ParamInOperateTranDtl;
        public GetOperateTranLstResult ParamInOperateTranDtl {
            get {
                if (_ParamInOperateTranDtl == null) {
                    _ParamInOperateTranDtl = new GetOperateTranLstResult();
                }
                return _ParamInOperateTranDtl;
            }
            set {
                Set(() => ParamInOperateTranDtl, ref _ParamInOperateTranDtl, value);
            }
        }

        private List<OperateDbService.GetDocumentResult> _originalOperateTranDtlPhotoLst;
        public List<OperateDbService.GetDocumentResult> OriginalOperateTranDtlPhotoLst {
            get {
                if (_originalOperateTranDtlPhotoLst == null) {
                    _originalOperateTranDtlPhotoLst = new List<OperateDbService.GetDocumentResult>();
                }
                return _originalOperateTranDtlPhotoLst;
            }
            set {
                Set(() => OriginalOperateTranDtlPhotoLst, ref _originalOperateTranDtlPhotoLst, value);
            }
        }

        //private ObservableCollection<GetDocumentByCategoryTypeResult> _photoLst;
        //public ObservableCollection<GetDocumentByCategoryTypeResult> PhotoLst {
        //    get { return _photoLst; }

        //    set {
        //        Set(() => PhotoLst, ref _photoLst, value);
        //    }
        //}

        private ObservableCollection<GetOperateTranSeqSectionSiteResult> _OperateTranDtlSeqLst;
        public ObservableCollection<GetOperateTranSeqSectionSiteResult> OperateTranDtlSeqLst {
            get {
                return _OperateTranDtlSeqLst;
            }
            set {
                Set(() => OperateTranDtlSeqLst, ref _OperateTranDtlSeqLst, value);
            }
        }

        private ObservableCollection<GetOperateTranCompLstResult> _OperateTranCompLst;
        public ObservableCollection<GetOperateTranCompLstResult> OperateTranCompLst {
            get {
                if (_OperateTranCompLst == null) {
                    _OperateTranCompLst = new ObservableCollection<GetOperateTranCompLstResult>();
                }
                return _OperateTranCompLst;
            }
            set { Set(() => OperateTranCompLst, ref _OperateTranCompLst, value); }
        }

        //這個是為了記錄下最開始的佔成，因為佔成修改(開場之後，離場之前有修改)的時候要發SMS
        private ObservableCollection<GetOperateTranCompLstResult> _OrgOperateTranCompLst;
        public ObservableCollection<GetOperateTranCompLstResult> OrgOperateTranCompLst {
            get {
                if (_OrgOperateTranCompLst == null) {
                    _OrgOperateTranCompLst = new ObservableCollection<GetOperateTranCompLstResult>();
                }
                return _OrgOperateTranCompLst;
            }
            set { Set(() => OrgOperateTranCompLst, ref _OrgOperateTranCompLst, value); }
        }

        private ObservableCollection<GetOperateTranDtlPhotoLstResult> _OperateTranDtlPhotoLst;
        public ObservableCollection<GetOperateTranDtlPhotoLstResult> OperateTranDtlPhotoLst {
            get {
                if (_OperateTranDtlPhotoLst == null) {
                    _OperateTranDtlPhotoLst = new ObservableCollection<GetOperateTranDtlPhotoLstResult>();
                }
                return _OperateTranDtlPhotoLst;
            }
            set { Set(() => OperateTranDtlPhotoLst, ref _OperateTranDtlPhotoLst, value); }
        }

        private ObservableCollection<GetOperateTranCustHisLstResult> _OperateTranCustHisLst;
        public ObservableCollection<GetOperateTranCustHisLstResult> OperateTranCustHisLst {
            get {
                if (_OperateTranCustHisLst == null) {
                    _OperateTranCustHisLst = new ObservableCollection<GetOperateTranCustHisLstResult>();
                }
                return _OperateTranCustHisLst;
            }
            set { Set(() => OperateTranCustHisLst, ref _OperateTranCustHisLst, value); }
        }

        private ObservableCollection<OP_GetRollTranDtlByOperateTranDtlRIDResult> _RollTranDtlByOperateTranDtlRIDLst;
        public ObservableCollection<OP_GetRollTranDtlByOperateTranDtlRIDResult> RollTranDtlByOperateTranDtlRIDLst {
            get { return _RollTranDtlByOperateTranDtlRIDLst; }
            set { Set(() => RollTranDtlByOperateTranDtlRIDLst, ref _RollTranDtlByOperateTranDtlRIDLst, value); }
        }

        private ObservableCollection<GetOperateTranStaffResult> __FollowStaffLst;
        public ObservableCollection<GetOperateTranStaffResult> FollowStaffLst {
            get { return __FollowStaffLst; }
            set { Set(() => FollowStaffLst, ref __FollowStaffLst, value); }
        }

        private ObservableCollection<GetOperateTableHisListResult> __OperateTableHisLst;
        public ObservableCollection<GetOperateTableHisListResult> OperateTableHisLst {
            get { return __OperateTableHisLst; }
            set { Set(() => OperateTableHisLst, ref __OperateTableHisLst, value); }
        }

        private ShiftUserModel __getShiftUserModel = new ShiftUserModel();

        private List<OpFaceModel> __opFaceLst = new List<OpFaceModel>();
        private List<GetCustomerMappingByCustRIDResult> __customerMappingByCustRIDLst = new List<GetCustomerMappingByCustRIDResult>();

        private ObservableCollection<GetOperateTranSettleDtlByOperateTranRIDResult> _OperateTranSettleDtlByOperateTranRIDLst;
        public ObservableCollection<GetOperateTranSettleDtlByOperateTranRIDResult> OperateTranSettleDtlByOperateTranRIDLst {
            get { return _OperateTranSettleDtlByOperateTranRIDLst; }
            set { Set(() => OperateTranSettleDtlByOperateTranRIDLst, ref _OperateTranSettleDtlByOperateTranRIDLst, value); }
        }

        private ObservableCollection<GetOperateTranTripLstResult> _OperateTranTirpLst_Org;
        public ObservableCollection<GetOperateTranTripLstResult> OperateTranTirpLst_Org {
            get { return _OperateTranTirpLst_Org; }
            set { Set(() => OperateTranTirpLst_Org, ref _OperateTranTirpLst_Org, value); }
        }

        private ObservableCollection<GetOperateTranTripLstResult> _OperateTranTirpLst;
        public ObservableCollection<GetOperateTranTripLstResult> OperateTranTirpLst {
            get { return _OperateTranTirpLst; }
            set { Set(() => OperateTranTirpLst, ref _OperateTranTirpLst, value); }
        }


        private string _TxtAdminPwd;
        public string TxtAdminPwd {
            get {

                return _TxtAdminPwd;
            }
            set { Set(() => TxtAdminPwd, ref _TxtAdminPwd, value); }
        }

        private string _TxtAgentComm;
        public string TxtAgentComm {
            get {

                return _TxtAgentComm;
            }
            set { Set(() => TxtAgentComm, ref _TxtAgentComm, value); }
        }

        private string _TxtAgentSalary;
        public string TxtAgentSalary {
            get {

                return _TxtAgentSalary;
            }
            set { Set(() => TxtAgentSalary, ref _TxtAgentSalary, value); }
        }

        private string _TxtOutsideOperate;
        public string TxtOutsideOperate {
            get {

                return _TxtOutsideOperate;
            }
            set { Set(() => TxtOutsideOperate, ref _TxtOutsideOperate, value); }
        }

        private decimal _TxtRolling;
        public decimal TxtRolling {
            get {

                return _TxtRolling;
            }
            set { Set(() => TxtRolling, ref _TxtRolling, value); }
        }

        private decimal _TxtWinLoss;
        public decimal TxtWinLoss {
            get {

                return _TxtWinLoss;
            }
            set { Set(() => TxtWinLoss, ref _TxtWinLoss, value); }
        }

        private decimal _TxtLastSeqCapital;
        public decimal TxtLastSeqCapital {
            get {

                return _TxtLastSeqCapital;
            }
            set { Set(() => TxtLastSeqCapital, ref _TxtLastSeqCapital, value); }
        }

        private decimal _TxtCommRate;
        public decimal TxtCommRate {
            get {

                return _TxtCommRate;
            }
            set { Set(() => TxtCommRate, ref _TxtCommRate, value); }
        }

        private decimal _TxtCustCurrencyRate;
        public decimal TxtCustCurrencyRate {
            get {

                return _TxtCustCurrencyRate;
            }
            set { Set(() => TxtCustCurrencyRate, ref _TxtCustCurrencyRate, value); }
        }

        private decimal _TxtCapitalCurrencyRate;
        public decimal TxtCapitalCurrencyRate {
            get {

                return _TxtCapitalCurrencyRate;
            }
            set { Set(() => TxtCapitalCurrencyRate, ref _TxtCapitalCurrencyRate, value); }
        }

        private decimal _TxtWinLose;
        public decimal TxtWinLose {
            get {

                return _TxtWinLose;
            }
            set { Set(() => TxtWinLose, ref _TxtWinLose, value); }
        }

        private decimal? _TxtCurSectionWinLoss;
        public decimal? TxtCurSectionWinLoss {
            get {

                return _TxtCurSectionWinLoss;
            }
            set { Set(() => TxtCurSectionWinLoss, ref _TxtCurSectionWinLoss, value); }
        }

        private string _TxtCustCurrency;
        public string TxtCustCurrency {
            get {
                return _TxtCustCurrency;
            }
            set { Set(() => TxtCustCurrency, ref _TxtCustCurrency, value); }
        }

        private string _CustRecentGameRefNo;
        public string CustRecentGameRefNo {
            get {
                return _CustRecentGameRefNo;
            }
            set { Set(() => CustRecentGameRefNo, ref _CustRecentGameRefNo, value); }
        }

        private decimal _PercentageTotalVal;
        public decimal PercentageTotalVal {
            get {
                if (OperateTranCompLst != null && OperateTranCompLst.Count > 0) {
                    _PercentageTotalVal = 0;
                    foreach (var item in OperateTranCompLst) {
                        item.wRatio = item.wRatioWithNull ?? 0;
                        _PercentageTotalVal += item.wRatio;
                    }
                }
                return _PercentageTotalVal;
            }
            set {
                Set(() => PercentageTotalVal, ref _PercentageTotalVal, value);
            }
        }

        private string _TxtOperateSettleInfo;
        public string TxtOperateSettleInfo {
            get {
                if (string.IsNullOrEmpty(_TxtOperateSettleInfo)) {
                    _TxtOperateSettleInfo = Lang.txtOperateSettleInfo_HKD;
                }
                return _TxtOperateSettleInfo;
            }
            set {
                Set(() => TxtOperateSettleInfo, ref _TxtOperateSettleInfo, value);
            }
        }

        private decimal? _TxtAddSpecialCapital;
        public decimal? TxtAddSpecialCapital {
            get {

                return _TxtAddSpecialCapital;
            }
            set {
                Set(() => TxtAddSpecialCapital, ref _TxtAddSpecialCapital, value);
                OperateTranDtl.wOnTableCapitalAmt = (OperateTranDtl.wCurSectionCapital ?? 0) + (_TxtAddSpecialCapital ?? 0);//20174-07-14 加本金的時候要順便改本場出碼本金和本局出碼本金
                OperateTranDtl.wOpenAmountStr = Func.GetValueByBase((OperateTranDtl.wCurSectionCapital ?? 0) + (_TxtAddSpecialCapital ?? 0)).ToString(ConstantString.STR_AMT_FORMAT);//上一場要算上輸贏數為續場時候的開工金額
                OperateTranDtl.wCurSectionRealCapital = OperateTranDtl.wOnTableCapitalAmt;
                CalcwAmount();//#35269 2017-07-20 结算金额是可以手动填的，默认是本金 * 汇率
            }
        }

        private decimal? _TxtCurSectionOrgCapital;
        public decimal? TxtCurSectionOrgCapital {
            get {
                return _TxtCurSectionOrgCapital;
            }
            set {
                Set(() => TxtCurSectionOrgCapital, ref _TxtCurSectionOrgCapital, value);
                //if (IsEnableNumOnTableCapitalAmt) {
                //    OperateTranDtl.wOnTableCapitalAmt = _TxtCurSectionOrgCapital;
                //}
                if (__origPageActionType == ActionType.INSERT || IsEnableNumAmountCapital == true) {//新增单的时候,或者第一場第一局設定中 要聯動改變以下金額,
                    OperateTranDtl.wCurSectionCapital = _TxtCurSectionOrgCapital;
                    OperateTranDtl.wCurSectionOrgCapital = _TxtCurSectionOrgCapital;
                    OperateTranDtl.wCurSectionCompCapital = _TxtCurSectionOrgCapital;
                    OperateTranDtl.wCurSectionRealCapital = _TxtCurSectionOrgCapital;
                    CalcwAmount();//#35269 2017-07-20 结算金额是可以手动填的，默认是本金 * 汇率
                }
            }
        }

        private bool _IsEnableCbPlayType = true;
        public bool IsEnableCbPlayType {
            get {
                return _IsEnableCbPlayType;
            }
            set {
                Set(() => IsEnableCbPlayType, ref _IsEnableCbPlayType, value);
            }
        }

        private bool _IsEnableLbOpeTranComp = true;
        public bool IsEnableLbOpeTranComp {
            get {
                return _IsEnableLbOpeTranComp;
            }
            set {
                Set(() => IsEnableLbOpeTranComp, ref _IsEnableLbOpeTranComp, value);
            }
        }

        private bool _IsEnableTbCustName;
        public bool IsEnableTbCustName {
            get {
                return _IsEnableTbCustName;
            }
            set {
                Set(() => IsEnableTbCustName, ref _IsEnableTbCustName, value);
            }
        }

        private bool _IsEnableTbGunterID = true;
        public bool IsEnableTbGunterID {
            get {
                return _IsEnableTbGunterID;
            }
            set {
                Set(() => IsEnableTbGunterID, ref _IsEnableTbGunterID, value);
            }
        }

        private bool _IsEnableTbGunterLogin = true;
        public bool IsEnableTbGunterLogin {
            get {
                return _IsEnableTbGunterLogin;
            }
            set {
                Set(() => IsEnableTbGunterLogin, ref _IsEnableTbGunterLogin, value);
            }
        }

        private bool _IsEnableTbGunterPassword = true;
        public bool IsEnableTbGunterPassword {
            get {
                return _IsEnableTbGunterPassword;
            }
            set {
                Set(() => IsEnableTbGunterPassword, ref _IsEnableTbGunterPassword, value);
            }
        }

        private bool _IsEnableNewSite = true;
        public bool IsEnableNewSite {
            get {
                return _IsEnableNewSite;
            }
            set {
                Set(() => IsEnableNewSite, ref _IsEnableNewSite, value);
            }
        }

        private bool _IsEnableNumTax = true;
        public bool IsEnableNumTax {
            get {
                return _IsEnableNumTax;
            }
            set {
                Set(() => IsEnableNumTax, ref _IsEnableNumTax, value);
            }
        }

        private bool _IsEnableCbCommType;
        public bool IsEnableCbCommType {
            get {
                return _IsEnableCbCommType;
            }
            set {
                Set(() => IsEnableCbCommType, ref _IsEnableCbCommType, value);
            }
        }

        private bool _IsEnableCbCapitalCurrCode = true;
        public bool IsEnableCbCapitalCurrCode {
            get {
                return _IsEnableCbCapitalCurrCode;
            }
            set {
                Set(() => IsEnableCbCapitalCurrCode, ref _IsEnableCbCapitalCurrCode, value);
            }
        }

        private bool _IsEnableCbSettleCurrCode = true;
        public bool IsEnableCbSettleCurrCode {
            get {
                return _IsEnableCbSettleCurrCode;
            }
            set {
                Set(() => IsEnableCbSettleCurrCode, ref _IsEnableCbSettleCurrCode, value);
            }
        }

        private bool _IsEnableNumAmountCapital = false;
        public bool IsEnableNumAmountCapital {
            get {
                return _IsEnableNumAmountCapital;
            }
            set {
                Set(() => IsEnableNumAmountCapital, ref _IsEnableNumAmountCapital, value);
            }
        }

        private bool _IsEnableCbCusCurrCode = true;
        public bool IsEnableCbCusCurrCode {
            get {
                return _IsEnableCbCusCurrCode;
            }
            set {
                Set(() => IsEnableCbCusCurrCode, ref _IsEnableCbCusCurrCode, value);
            }
        }

        private bool _IsEnableCapFxRateProd = true;
        public bool IsEnableCapFxRateProd {
            get {
                return _IsEnableCapFxRateProd;
            }
            set {
                Set(() => IsEnableCapFxRateProd, ref _IsEnableCapFxRateProd, value);
            }
        }

        private bool _IsEnableCapFxRateDivide = true;
        public bool IsEnableCapFxRateDivide {
            get {
                return _IsEnableCapFxRateDivide;
            }
            set {
                Set(() => IsEnableCapFxRateDivide, ref _IsEnableCapFxRateDivide, value);
            }
        }

        private bool _IsEnableCapToCompFxRateProd = true;
        public bool IsEnableCapToCompFxRateProd {
            get {
                return _IsEnableCapToCompFxRateProd;
            }
            set {
                Set(() => IsEnableCapToCompFxRateProd, ref _IsEnableCapToCompFxRateProd, value);
            }
        }

        private bool _IsEnableCapToCompFxRateDivide = true;
        public bool IsEnableCapToCompFxRateDivide {
            get {
                return _IsEnableCapToCompFxRateDivide;
            }
            set {
                Set(() => IsEnableCapToCompFxRateDivide, ref _IsEnableCapToCompFxRateDivide, value);
            }
        }

        private bool _IsEnableNumCustFxRateProd = true;
        public bool IsEnableNumCustFxRateProd {
            get {
                return _IsEnableNumCustFxRateProd;
            }
            set {
                Set(() => IsEnableNumCustFxRateProd, ref _IsEnableNumCustFxRateProd, value);
            }
        }

        private bool _IsEnableNumCustFxRateDivide = true;
        public bool IsEnableNumCustFxRateDivide {
            get {
                return _IsEnableNumCustFxRateDivide;
            }
            set {
                Set(() => IsEnableNumCustFxRateDivide, ref _IsEnableNumCustFxRateDivide, value);
            }
        }

        private bool _IsEnableNumCustToCompFxRateProd = true;
        public bool IsEnableNumCustToCompFxRateProd {
            get {
                return _IsEnableNumCustToCompFxRateProd;
            }
            set {
                Set(() => IsEnableNumCustToCompFxRateProd, ref _IsEnableNumCustToCompFxRateProd, value);
            }
        }

        private bool _IsEnableNumCustToCompFxRateDivide = true;
        public bool IsEnableNumCustToCompFxRateDivide {
            get {
                return _IsEnableNumCustToCompFxRateDivide;
            }
            set {
                Set(() => IsEnableNumCustToCompFxRateDivide, ref _IsEnableNumCustToCompFxRateDivide, value);
            }
        }

        private bool _IsEnableNumAmount = true;
        public bool IsEnableNumAmount {
            get {
                return _IsEnableNumAmount;
            }
            set {
                Set(() => IsEnableNumAmount, ref _IsEnableNumAmount, value);
            }
        }

        private bool _IsEnableTbAgentCommPent = true;
        public bool IsEnableTbAgentCommPent {
            get {
                return _IsEnableTbAgentCommPent;
            }
            set {
                Set(() => IsEnableTbAgentCommPent, ref _IsEnableTbAgentCommPent, value);
            }
        }

        private bool _IsEnableNumDrag = true;
        public bool IsEnableNumDrag {
            get {
                return _IsEnableNumDrag;
            }
            set {
                Set(() => IsEnableNumDrag, ref _IsEnableNumDrag, value);
            }
        }

        private bool _IsEnableBtnAddOpeTranComp = true;
        public bool IsEnableBtnAddOpeTranComp {
            get {
                return _IsEnableBtnAddOpeTranComp;
            }
            set {
                Set(() => IsEnableBtnAddOpeTranComp, ref _IsEnableBtnAddOpeTranComp, value);
            }
        }

        private bool _IsEnableNumRolling = true;
        public bool IsEnableNumRolling {
            get {
                return _IsEnableNumRolling;
            }
            set {
                Set(() => IsEnableNumRolling, ref _IsEnableNumRolling, value);
            }
        }

        private bool _IsEnableNumWinlose = true;
        public bool IsEnableNumWinlose {
            get {
                return _IsEnableNumWinlose;
            }
            set {
                Set(() => IsEnableNumWinlose, ref _IsEnableNumWinlose, value);
            }
        }

        private bool _IsEnableCbSite = true;
        public bool IsEnableCbSite {
            get {
                return _IsEnableCbSite;
            }
            set {
                Set(() => IsEnableCbSite, ref _IsEnableCbSite, value);
            }
        }

        private bool _IsEnableChkIsMainIntroduce = true;
        public bool IsEnableChkIsMainIntroduce {
            get {
                return _IsEnableChkIsMainIntroduce;
            }
            set {
                Set(() => IsEnableChkIsMainIntroduce, ref _IsEnableChkIsMainIntroduce, value);
            }
        }

        private bool _IsEnableIsAllowSubmitRatio = true;
        public bool IsEnableIsAllowSubmitRatio {
            get {
                return _IsEnableIsAllowSubmitRatio;
            }
            set {
                Set(() => IsEnableIsAllowSubmitRatio, ref _IsEnableIsAllowSubmitRatio, value);
            }
        }

        private bool _IsEnableChkIsBPlayCutOff = true;
        public bool IsEnableChkIsBPlayCutOff {
            get {
                return _IsEnableChkIsBPlayCutOff;
            }
            set {
                Set(() => IsEnableChkIsBPlayCutOff, ref _IsEnableChkIsBPlayCutOff, value);
            }
        }

        private bool _IsEnableCbStatusOpearate = true;
        public bool IsEnableCbStatusOpearate {
            get {
                return _IsEnableCbStatusOpearate;
            }
            set {
                Set(() => IsEnableCbStatusOpearate, ref _IsEnableCbStatusOpearate, value);
            }
        }

        private bool _IsEnableGameSettle = false;
        public bool IsEnableGameSettle {
            get {
                return _IsEnableGameSettle;
            }
            set {
                Set(() => IsEnableGameSettle, ref _IsEnableGameSettle, value);
            }
        }

        private bool _IsEnableNumOnTableCapitalAmt = true;
        public bool IsEnableNumOnTableCapitalAmt {
            get {
                return _IsEnableNumOnTableCapitalAmt;
            }
            set {
                Set(() => IsEnableNumOnTableCapitalAmt, ref _IsEnableNumOnTableCapitalAmt, value);
            }
        }

        private bool _IsEnableTbOpenBalanceRemark = true;
        public bool IsEnableTbOpenBalanceRemark {
            get {
                return _IsEnableTbOpenBalanceRemark;
            }
            set {
                Set(() => IsEnableTbOpenBalanceRemark, ref _IsEnableTbOpenBalanceRemark, value);
            }
        }

        private bool _IsEnableChIsBPlayCutOff = true;
        public bool IsEnableChIsBPlayCutOff {
            get {
                return _IsEnableChIsBPlayCutOff;
            }
            set {
                Set(() => IsEnableChIsBPlayCutOff, ref _IsEnableChIsBPlayCutOff, value);
            }
        }

        private bool _IsEnableOnTableCapitalAmt = true;
        public bool IsEnableOnTableCapitalAmt {
            get {
                return _IsEnableOnTableCapitalAmt;
            }
            set {
                Set(() => IsEnableOnTableCapitalAmt, ref _IsEnableOnTableCapitalAmt, value);
            }
        }

        private bool __IsEnableFollow = false;
        public bool IsEnableFollow {
            get { return __IsEnableFollow; }
            set { Set(() => IsEnableFollow, ref __IsEnableFollow, value); }
        }

        private bool __IsEnabledbtnSectionRatio = false;
        public bool IsEnabledbtnSectionRatio {
            get { return __IsEnabledbtnSectionRatio; }
            set { Set(() => IsEnabledbtnSectionRatio, ref __IsEnabledbtnSectionRatio, value); }
        }

        private bool _IsEnableLastSectionOnTableCapitalAmt = true;
        public bool IsEnableLastSectionOnTableCapitalAmt {
            get {
                return _IsEnableLastSectionOnTableCapitalAmt;
            }
            set {
                Set(() => IsEnableLastSectionOnTableCapitalAmt, ref _IsEnableLastSectionOnTableCapitalAmt, value);
            }
        }

        private bool _IsEnableOpenAmountStr = true;
        public bool IsEnableOpenAmountStr {
            get {
                return _IsEnableOpenAmountStr;
            }
            set {
                Set(() => IsEnableOpenAmountStr, ref _IsEnableOpenAmountStr, value);
            }
        }

        private bool __IsFollowStaffInGrp = false;

        private bool _IsEnableTbCommDay = true;
        public bool IsEnableTbCommDay {
            get {
                return _IsEnableTbCommDay;
            }
            set {
                Set(() => IsEnableTbCommDay, ref _IsEnableTbCommDay, value);
            }
        }

        private string _TxtFollowerCName;
        public string TxtFollowerCName {
            get {

                return _TxtFollowerCName;
            }
            set { Set(() => TxtFollowerCName, ref _TxtFollowerCName, value); }
        }

        private bool _IsEnableAddOperateTableHis = true;
        public bool IsEnableAddOperateTableHis {
            get {
                return _IsEnableAddOperateTableHis;
            }
            set {
                Set(() => IsEnableAddOperateTableHis, ref _IsEnableAddOperateTableHis, value);
            }
        }

        private bool _IsBusyCtrlOperateTableHis;
        public bool IsBusyCtrlOperateTableHis {
            get {
                return _IsBusyCtrlOperateTableHis;
            }
            set {
                Set(() => IsBusyCtrlOperateTableHis, ref _IsBusyCtrlOperateTableHis, value);
            }
        }

        private bool _IsBusyCtrlOperateTranTirp;
        public bool IsBusyCtrlOperateTranTirp {
            get {
                return _IsBusyCtrlOperateTranTirp;
            }
            set {
                Set(() => IsBusyCtrlOperateTranTirp, ref _IsBusyCtrlOperateTranTirp, value);
            }
        }

        private string _InputBindRefNo;
        public string InputBindRefNo {
            get {

                return _InputBindRefNo;
            }
            set { Set(() => InputBindRefNo, ref _InputBindRefNo, value); }
        }

        private bool _IsEnabledBindRefNo;
        public bool IsEnabledBindRefNo {
            get {
                return _IsEnabledBindRefNo;
            }
            set {
                Set(() => IsEnabledBindRefNo, ref _IsEnabledBindRefNo, value);
            }
        }

        private bool _IsEnabledCleanBindRefNo;
        public bool IsEnabledCleanBindRefNo {
            get {
                return _IsEnabledCleanBindRefNo;
            }
            set {
                Set(() => IsEnabledCleanBindRefNo, ref _IsEnabledCleanBindRefNo, value);
            }
        }

        private string _BindingRefNo;
        public string BindingRefNo {
            get {

                return _BindingRefNo;
            }
            set { Set(() => BindingRefNo, ref _BindingRefNo, value); }
        }
        #endregion

        #region functions
        /// <summary>
        /// 
        /// </summary>
        /// <param name="pIsPreload">Preload,時才NewDate</param>
        private void LoadData(bool pIsPreload = true) {

            if (pIsPreload) {
                if (ParamIn.bData != null && ParamIn.bData is GetOperateTranLstResult) {
                    ParamInOperateTranDtl = ParamIn.bData as GetOperateTranLstResult;
                } else if (ParamIn.bData != null && ParamIn.bData is GetOperateTranDtl_ByCustomerListResult) {
                    GetOperateTranDtl_ByCustomerListResult _tranDtl = ParamIn.bData as GetOperateTranDtl_ByCustomerListResult;
                    ParamInOperateTranDtl = new GetOperateTranLstResult() { RowID = _tranDtl.RowID, wOperateTranRID = _tranDtl.wOperateTranRID, wLastSectionNo = _tranDtl.wLastSectionNo, wSectionNo = _tranDtl.wSectionNo };
                }
            } else {
                if (!__isHavePlaceStaff) {//不需要確認
                    ParamInOperateTranDtl.wSectionNo = ParamInOperateTranDtl.wSectionNo + 1;//修改佔成局號需要加1
                }
            }
            LoadOperateTranDtl(pIsPreload);
            //SelectedCommType = OperateTranDtl.wCommType;

            LoadOpTranDtlPhoto();
            //2018-03-05 17:32 LoadOpCustPhotoDtl更改為Load完OperateTranDtl后再Load, 因為Function里面會從OperateTranDtl取值
            //LoadOpCustPhotoDtl();
        }

        private void NewData() {
            if (__origPageActionType == ActionType.CONTINUE) {
                OperateTranDtl.RowID = 0;
                OperateTranDtl.wSeqNo = OperateTranDtl.wSeqNo + 1;
                OperateTranDtl.wLastSectionNo = 1;
                OperateTranDtl.wSectionNo = 1;
                OperateTranDtl.wCompNo = LoginInfo.wCompNo;
                OperateTranDtl.wCageCodeIn = LoginInfo.wCageCodeIn;
                OperateTranDtl.wCurDateTime = DateTime.UtcNow.AddHours(8);
                OperateTranDtl.wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8);
                OperateTranDtl.wShift = LoginInfo.wInputShift.First();
                OperateTranDtl.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                OperateTranDtl.wRemark = "";
                OperateTranDtl.wExtRemark = "";
                OperateTranDtl.wStatusPlace = "1";
                OperateTranDtl.wStatusOperate = "1";
                OperateTranDtl.wStatusSMS = "0";
                OperateTranDtl.wCapital = OperateTranDtl.wCapital + OperateTranDtl.wTotalWinLoss;
                OperateTranDtl.wCurSectionCapital = OperateTranDtl.wCurSectionCapital + OperateTranDtl.wTotalWinLoss;
                OperateTranDtl.wCapitalTemp = 0;
                OperateTranDtl.wCapitalTempSMS = 0;
                OperateTranDtl.wNewGameSite = "";
                OperateTranDtl.wSendAgentSMS = 'N';
                OperateTranDtl.wIsAdminMode = "N";
                OperateTranDtl.wCompGroup = LoginInfo.wCompGroupID;
                OperateTranDtl.wFollowStaff = null;
                OperateTranDtl.wOpenBalance = null;
                OperateTranDtl.wRolling = 0;
                OperateTranDtl.wWinLoss = 0;
                OperateTranDtl.wCurSectionRolling = 0;
                OperateTranDtl.wCurSectionWinLoss = 0;
                OperateTranDtl.wIsOpened = false;
                OperateTranDtl.wOpenAmountStr = Func.GetValueByBase(OperateTranDtl.wCurSectionCapital).ToString(ConstantString.STR_AMT_FORMAT);//上一場要算上輸贏數為續場時候的開工金額

                TxtCurSectionOrgCapital = OperateTranDtl.wCurSectionOrgCapital;
                //__Continue = true;
                //2016-10-21 Task #23198 Rollsmary營運管理 Phase2 (OP#4531) 每場有可以轉變佔成比例 
                IsEnableLbOpeTranComp = true;
                IsEnableBtnAddOpeTranComp = true;
                IsEnableFollow = false;
                VisAddSpecialCapital = Visibility.Visible;//續場的時候可以加本金
            } else if (OperateTranDtlLst.Count == 0 || __origPageActionType == ActionType.INSERT) {
                OperateTranDtl = new GetOperateTranDtlResult() {
                    wSeqNo = 1,
                    wLastSectionNo = 1,
                    wSectionNo = 1,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                    wShift = LoginInfo.wInputShift.First(),
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wCustomerRID = 0,
                    wGameSite = LoginInfo.wCompNo.ToString(),
                    wGameSiteTax = 0,
                    wRollTranNo = "0",
                    wCommType = "1",
                    wCustCurrCode = LoginInfo.wCurrCode,
                    wCapitalCurrCode = LoginInfo.wCurrCode,
                    wCustFxRate = 1,
                    wCapitalFxRate = 1,
                    wCustFxRateDiv = 1,
                    wCapitalFxRateDiv = 1,
                    wAmount = 0,
                    wRolling = 0,
                    wWinLoss = 0,
                    wStatusOperate = "1",
                    wStatusPlace = "1",
                    wStatusSMS = "0",
                    wRemark = "",
                    wExtRemark = "",
                    wSendAgentSMS = 'N',
                    wCapital = 0,
                    wCurSectionCapital = 0,
                    wCurSectionOrgCapital = 0,
                    wCapitalTemp = 0,
                    wCapitalTempSMS = 0,
                    wTableName = "",
                    wCustToCompFxRate = 1,
                    wCustToCompFxRateDiv = 1,
                    wCapitalToCompFxRate = 1,
                    wCapitalToCompFxRateDiv = 1,
                    wCompCommRate = LoginInfo.wOperateCompCommRate,
                    wIsAdminMode = "N",
                    wIsMainIntroduce = 'Y',
                    wOnTableCapitalAmt = 0,
                    wIsAllowSubmitRatio = 'N',
                    wIsBPlayCutOff = 'N',
                    wSettleCurrCode = "HKD",
                    wOpenAmountStr = ""
                };
                TxtCurSectionOrgCapital = 0;
                IsEnableNumAmountCapital = true;//新增單的是本金可以修改
                __tmpAmountF = 0;
                __tmpCustFixRate = 0;
                __tmpCapitalFixRate = 0;
                IsEnableFollow = false;
                IsEnableAddOperateTableHis = false;//新增單的時候，不給報數
                //第一次加載的時候需要默認值
                if (LookUpByTypeLst != null && LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && s.wType == "COMMTYPERATE") != null) {
                    OperateTranDtl.wCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && s.wType == "COMMTYPERATE").Select(p => p.wTitle).FirstOrDefault());
                } else {
                    OperateTranDtl.wCommRate = 0;
                }
            } else {
                VisRefreshStatus = Visibility.Visible;
                LoadRollTranDtlByOperateTranDtlRID(OperateTranDtl.wRefNo);
            }

            //Set ActionType to Continue if wSeqNo > 1, 為了判斷發送SMS的時候是否為CONTINUE
            if (PageActionType == ActionType.EDIT && OperateTranDtl.wSeqNo > 1) {
                PageActionType = ActionType.CONTINUE;
            }

            IsEnableCbCommType = true;
            __oldOperateStatus = OperateTranDtl.wStatusOperate;
            UcAgentVM.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;
            UcCustomerVM.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;

            if ((OperateTranDtl.wCustomerRID ?? 0) != 0) {
                UcCustomerVM.wCustomerRID = OperateTranDtl.wCustomerRID;
            } else {
                UcCustomerVM.wCustomerRID = 0;
                UcCustomerVM.wCustCName = OperateTranDtl.wCustCName;
            }
            UcAgentIntroducerVM.wAgentCodeIn = OperateTranDtl.wIntroducer;

            LoadOtherData();
        }

        private void LoadOtherData() {
            __gameSeq = OperateTranDtl.wSeqNo;
            CheckStatus(OperateTranDtl.wStatusPlace, OperateTranDtl.wStatusOperate, OperateTranDtl.wOperateTranRID);
            VisCapitalTemp = (OperateTranDtl.wStatusOperate == "5") ? Visibility.Visible : Visibility.Collapsed;
            VisOpenBalanceRemark = OperateTranDtl.wSeqNo == 1 ? Visibility.Collapsed : Visibility.Visible;
            if (OperateTranDtl.wSeqNo > 1 && OperateTranDtl.wStatusOperate == "1") {
                RecEdiitibility(false);
                IsEnableTbGunterID = IsEnableTbGunterLogin = IsEnableTbGunterPassword = UcAgentVM.wIsEnabled =
                    IsEnableTbOpenBalanceRemark = true;
                //IsEnableNumOnTableCapitalAmt = IsEnableTbOpenBalanceRemark = true;//2017-07-17本場出碼本金可以改

                //Rollsmary營運管理 Phase2 (OP#4531)   2. 每場有可以轉變佔成比例 
                IsEnableLbOpeTranComp = IsEnableBtnAddOpeTranComp = true;
                IsEnableNumAmountCapital = false;
            }

            if (OperateTranDtl.wStatusOperate == "1") {
                IsEnableCbSite = true;
                //修改為, 只有在未開場時或續場設定中才可以修改點成及拖數 2017-1-11 
                ReSetSettingStatus(OperateTranDtl.wStatusOperate);
            }

            if (OperateTranDtl.wCapitalCurrCode != OperateTranDtl.wCustCurrCode || OperateTranDtl.wCapitalFxRate != 1 || OperateTranDtl.wCapitalFxRateDiv != 1 || OperateTranDtl.wCapitalToCompFxRate != 1 || OperateTranDtl.wCapitalToCompFxRateDiv != 1) {
                //IsCheckedShowCapFxRate = true;
                VisSecondCurr = true;
            }
            LoadOperateTranSite();
            //LoadOpTranDtlPhoto();
            if (!string.IsNullOrEmpty(OperateTranDtl.wRefNoOutside)) {
                TxtOutsideOperate = ", " + OperateTranDtl.wRefNoOutside;
                VisOutsideOperate = Visibility.Visible;
            }

            //用App派貨的單唔可以改佔成, 如果要食到無人食，要包底開場，需要uncheck, saved, 再入來先可以改
            if ((OperateTranDtl.wIsAllowSubmitRatio ?? 'N') == 'Y') {
                IsEnableBtnAddOpeTranComp = IsEnableLbOpeTranComp = false;
            }

            if (OperateTranDtl.wStatusOperate == "11") {
                IsEnableChkIsBPlayCutOff = false;
            }

            ////第一局的時候本局出碼本金不可以修改 2017-07-17 本局出碼本金改為可以改的
            //if (OperateTranDtl.wLastSectionNo == 1 || OperateTranDtl.wSectionNo == 1) {
            //    IsEnableLastSectionOnTableCapitalAmt = false;
            //} else {
            //    IsEnableLastSectionOnTableCapitalAmt = true;
            //}

            //2017-04-17 當前場以前結束的局，跟單員工不可修改
            if (OperateTranDtl.wSectionNo != OperateTranDtl.wLastSectionNo) {
                IsEnableFollow = false;
            }

            LoadOpTranCustHis();
            LoadOperateTableHis(OperateTranDtl.wOperateTranRID);
            if (!string.IsNullOrWhiteSpace(OperateTranDtl.wRefNo)) {
                LoadOperateTranTirp(OperateTranDtl.wRefNo, "", null, "");
            } else if (__origPageActionType == ActionType.INSERT) {
                IsEnabledBindRefNo = true;
                IsEnabledCleanBindRefNo = false;
            }
        }

        private async void LoadOperateTranTirp(string pRefNo, string pOperateRefNo, long? pCustomerRID, string pCustCurrCode) {
            try {
                IsBusyCtrlOperateTranTirp = true;
                var rt = new GetOperateTranTripLstRt() { pRefNo = pRefNo, pOperateRefNo = pOperateRefNo, pCustomerRID = pCustomerRID, pCustCurrCode = pCustCurrCode };
                var rp = await __repositoryDb.GetOperateTranTirpLst(rt);
                if (rp.msg != "OK") {
                    ShowMessage(DialogType.Error, rp.msg);
                    return;
                } else {
                    OperateTranTirpLst = new ObservableCollection<GetOperateTranTripLstResult>(rp.wLst);
                    if (string.IsNullOrWhiteSpace(pOperateRefNo)) {
                        OperateTranTirpLst_Org = new ObservableCollection<GetOperateTranTripLstResult>(rp.wLst); ;
                    } else {
                        BindingRefNo = InputBindRefNo.ToUpper();
                        InputBindRefNo = "";
                    }
                }
                if (OperateTranDtl.wStatusOperate == "11") {
                    IsEnabledBindRefNo = false;
                    IsEnabledCleanBindRefNo = false;
                } else if (OperateTranTirpLst == null || OperateTranTirpLst.Count() == 0) {
                    IsEnabledBindRefNo = true;
                    IsEnabledCleanBindRefNo = false;
                } else {
                    IsEnabledBindRefNo = false;
                    IsEnabledCleanBindRefNo = true;
                }
            } finally {
                IsBusyCtrlOperateTranTirp = false;
            }
        }

        private async void LoadOperateTranDtl(bool pIsPreload = true) {
            try {
                IsBusy = true;
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.PrintCommand, false);
                var _rp = await __repositoryDb.GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = ParamInOperateTranDtl.RowID, pSectionNo = ParamInOperateTranDtl.wSectionNo });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        #region Join RollsMary  
                        /* //Join RollsMary 
                        ObservableCollection<GetOperateTranDtlResult> _OpTranLst = new ObservableCollection<GetOperateTranDtlResult>(_rp.wLst);                       
                         List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                         //mAgent
                         _keyList.AddRange(
                                    (from o in _OpTranLst
                                     group o by o.wAgentCodeIn into g
                                     select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                     );
                         //mAgent
                         _keyList.AddRange(
                                    (from o in _OpTranLst
                                     group o by o.wIntroducer into g
                                     select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );
                         //mUsr
                         _keyList.AddRange(
                              (from o in _OpTranLst
                               group o by o.wUpdBy into g
                               select new OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                             );
                         //mUsr
                         _keyList.AddRange(
                             (from o in _OpTranLst
                              group o by o.wStartBy into g
                              select new OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );
                         //mUsr
                         _keyList.AddRange(
                             (from o in _OpTranLst
                              group o by o.wEndBy into g
                              select new OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );
                         //mCustomer
                         _keyList.AddRange(
                             (from o in _OpTranLst
                              group o by o.wCustomerRID into g
                              select new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                            );
                         //mLookup
                         _keyList.AddRange(
                            (from o in _OpTranLst
                             group o by o.wGameSite into g
                             select new OpTableCodeKeyModel() { wTableName = "mLookup", wKey = g.Key.ToString() }).ToList()
                           );
                         //mCurrency
                         _keyList.AddRange(
                           (from o in _OpTranLst
                            group o by o.wCustCurrCode into g
                            select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                          );
                         //mCurrency
                         _keyList.AddRange(
                           (from o in _OpTranLst
                            group o by o.wCapitalCurrCode into g
                            select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                          );
                         //mCompany
                         _keyList.AddRange(
                         (from o in _OpTranLst
                          group o by o.wGameSite into g
                          select new OpTableCodeKeyModel() { wTableName = "mCompany", wKey = g.Key.ToString() }).ToList()
                        );
                         GetOpValue_OperateTranDtl_ByKeyListRp _valueRp = await __repository.GetOpValue_OperateTranDtl_ByKeyList(new GetOp_ByTableCodeKeyListRt() { pOpTableKeyList = _keyList.ToArray() });
                         if (_valueRp.msg == "OK") {
                             if (_valueRp.wRecordCount > 0) {
                                 List<GetOpValue_OperateTranDtl_ByKeyListResult> _valueList = new List<GetOpValue_OperateTranDtl_ByKeyListResult>(_valueRp.wLst);
                                 //mAgent
                                 _OpTranLst.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mAgent
                                 _OpTranLst.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                                 //mAgent
                                 _OpTranLst.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                                 //mAgent
                                 _OpTranLst.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mAgent
                                 _OpTranLst.ToList().ForEach(o => o.wIntroducerAgentCode_Display = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());

                                 //mUsr
                                 _OpTranLst.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mUsr
                                 _OpTranLst.ToList().ForEach(o => o.wUpdEName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueSecond).FirstOrDefault());
                                 //mUsr
                                 _OpTranLst.ToList().ForEach(o => o.wStartByCName = _valueList.Where(s => s.wKey == o.wStartBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mUsr
                                 _OpTranLst.ToList().ForEach(o => o.wEndByCName = _valueList.Where(s => s.wKey == o.wEndBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mCurrency
                                 _OpTranLst.ToList().ForEach(o => o.wLastSeqCustCurrencyCName = _valueList.Where(s => s.wKey == o.wCustCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mCurrency
                                 _OpTranLst.ToList().ForEach(o => o.wLastSeqCapitalCurrencyCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mCustomer
                                 _OpTranLst.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mLookup
                                 _OpTranLst.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mLookup").Select(c => c.wValueFirst).FirstOrDefault());
                                 //mCompany
                                 _OpTranLst.ToList().ForEach(o => {
                                     string temp = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mCompany").Select(c => c.wValueFirst).FirstOrDefault();
                                     o.wHaveStaff = string.IsNullOrEmpty(temp) ? (short)0 : short.Parse(temp);
                                 });}

                                 */

                        #endregion
                        OperateTranDtlLst = new ObservableCollection<GetOperateTranDtlResult>(_rp.wLst.OrderByDescending(s => s.wUpdDt));
                        OperateTranDtl = OperateTranDtlLst.FirstOrDefault();
                        //NewData();

                        IsEnableFollow = true;
                        if (!string.IsNullOrEmpty(OperateTranDtl.wFollowerCName)) {
                            TxtFollowerCName = Lang.wFollowStaff + ":" + OperateTranDtl.wFollowerCName;
                        }

                    }

                    // OperateTranDtl.wFollowStaff = OperateTranDtl.wFollowStaff ?? OperateTranDtl.wFollowerCName;
                    if (pIsPreload == true) {
                        NewData();
                    } else {
                        //這裡需要先清空本局的轉碼數和上下數，因為修改佔成后需要重新load
                        TxtCurSectionWinLoss = null;
                        OperateTranDtl.wCurSectionRollingWithNull = null;
                        LoadOtherData();
                    }

                    TxtCurSectionOrgCapital = OperateTranDtl.wCurSectionOrgCapital;
                    TxtWinLose = OperateTranDtl.wWinLoss;
                    if (OperateTranDtl.wCurSectionRolling != 0 || OperateTranDtl.wCurSectionWinLoss != 0 || (int.Parse(OperateTranDtl.wStatusOperate) >= 6 && OperateTranDtl.wStatusOperate != "7")) {
                        TxtCurSectionWinLoss = OperateTranDtl.wCurSectionWinLoss;
                        OperateTranDtl.wCurSectionRollingWithNull = OperateTranDtl.wCurSectionRolling;
                    }


                    __preStatusOperate = (OperateTranDtl != null) ? OperateTranDtl.wStatusOperate : string.Empty;
                    if (OperateTranDtl != null && OperateTranDtl.wStatusOperate == "11" && OperateTranDtl.wStatusPlace == "2") {
                        Set_CommandEnable(CommandLst.PrintCommand, true);
                    }

                    __orgOpenAmountStr = OperateTranDtl.wOpenAmountStr;//開工金額 R#31279 2017-05-08
                    __orgStatusPlace = OperateTranDtl.wStatusPlace;//最開始的場面狀態 R#31279 2017-05-09

                    if (UcGameSiteVM.GameSiteDataLst != null) {
                        __isFirstLoad = true;//R#36623 第一次加載的時候用原始的佣金率，手動變場地的時候再變
                        UcGameSiteVM.GameSiteData = UcGameSiteVM.GameSiteDataLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).FirstOrDefault();
                        __isFirstLoad = false;//R#36623 第一次加載的時候用原始的佣金率，手動變場地的時候再變
                    } else {
                        UcGameSiteVM.wTitleField = OperateTranDtl.wGameSiteName;
                    }
                    if (OperateTranDtl.RowID <= 0) {
                        UcCustomerVM.IsShowBlackCustMessage = true;
                    }

                    //因為TranComp要跟局數，而局數要從OperateTranDtl取得，所以修改到此
                    LoadOpTranComp();
                    SetVisCommDay();

                    //2018-03-05 17:32 LoadOpCustPhotoDtl更改為Load完OperateTranDtl后再Load, 因為Function里面會從OperateTranDtl取值
                    LoadOpCustPhotoDtl();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    if (OperateTranDtlLst != null) {
                        OperateTranDtlLst.Clear();
                    }
                }



            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
                Set_CommandEnable(CommandLst.SaveCommand, true);
            }
        }

        private async void LoadOperateTranSite() {
            if (__origPageActionType == ActionType.EDIT || __origPageActionType == ActionType.CONTINUE) {
                //var _rp = await __repositoryDb.GetOperateTranDtl(new GetOperateTranDtlRt() { pHRowID = ParamInOperateTranDtl.wHRowID });
                var _rp = await __repositoryDb.GetOperateTranSeqSectionSite(new GetOperateTranSeqSectionSiteRt() { pOperateTranRID = ParamInOperateTranDtl.wOperateTranRID });

                if (_rp.msg == "OK") {
                    OperateTranDtlSeqLst = new ObservableCollection<GetOperateTranSeqSectionSiteResult>(_rp.wLst.OrderBy(s => s.wSectionNo).OrderBy(s => s.wSeqNo));
                    GetOperateTranSeqSectionSiteResult _result = OperateTranDtlSeqLst.LastOrDefault();
                    if (_result != null) {
                        TxtRolling = _result.wTotalCurRolling;
                        TxtWinLoss = _result.wTotalCurWinLoss;
                        TxtLastSeqCapital = _result.wLastSeqCapital ?? 0;
                        TxtCommRate = _result.wLastSeqCommRate ?? 0;
                        TxtCustCurrencyRate = _result.wLastSeqCustFxRate ?? 0;
                        TxtCapitalCurrencyRate = _result.wLastSeqCapitalFxRate ?? 0;
                        TxtCustCurrency = _result.wLastSeqCustCurrencyCName;
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    if (OperateTranDtlSeqLst != null) {
                        OperateTranDtlSeqLst.Clear();
                    }
                }
            }
        }


        //private async void LoadGameSiteLst() {//這個地方缺少對OperateTranDtl.wNewGameSite的綁定問題,舊版是綁定到一個有數據源的TextBox,新版暫時直接用TextBox
        //    var rp = await __repositoryDb.OP_GetOperateGameSiteLst();

        //    if (rp.msg != "OK") {
        //        ShowMessage(DialogType.Error, rp.msg);
        //        return;
        //    } else {
        //        if (rp.wRecordCount > 0) {
        //            GameSiteLst = new ObservableCollection<OP_GetOperateGameSiteLstResult>(rp.wLst);
        //        } else {
        //            if (GameSiteLst != null) {
        //                GameSiteLst.Clear();
        //            } else {
        //                GameSiteLst = new ObservableCollection<OP_GetOperateGameSiteLstResult>();
        //            }
        //        }
        //        GameSiteLst.Insert(0, new OP_GetOperateGameSiteLstResult() { wCodeField = string.Empty, wHaveStaffField = 0, wTitleField = Lang.txtAddNewSite });
        //        if (OperateTranDtl != null) {
        //            //OperateTranDtl.wGameSite = GameSiteLst.Select(s => s.wCode).FirstOrDefault();
        //            RaisePropertyChanged("OperateTranDtl");//有可能先load完OperateTranDtl
        //        }
        //    }
        //}

        private void LoadLookUpByTypeLst() {
            var rp = __repositoryDb.GetLookUpByTypeLst(new GetLookUpByTypeLstRt() { pType = "COMMTYPERATE|COMMTYPE|COMMTYPERATE_D|COMM" });//2017-08-23將這個function改成同步的

            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    LookUpByTypeLst = new ObservableCollection<GetLookUpByTypeLstResult>(rp.wLst);
                    CommTypeOptLst = LookUpByTypeLst.Where(s => s.wType == "COMMTYPE").Select(x => new Option() {
                        Key = x.wCode,
                        Title = x.wTitle
                    }).ToList();
                    CommOptLst = LookUpByTypeLst.Where(s => s.wType == "COMM").Select(x => new Option() {
                        Key = x.wCode,
                        Title = x.wTitle
                    }).ToList();
                    //if (OperateTranDtl != null) {//2017-08-23 改成同步后就不需要這一句
                    //    RaisePropertyChanged("OperateTranDtl");//有可能先Load完OperateTranDtl
                    //}
                } else {
                    if (LookUpByTypeLst != null) {
                        LookUpByTypeLst.Clear();
                    }

                    if (CommTypeOptLst != null) {
                        CommTypeOptLst.Clear();
                    }

                    if (CommOptLst != null) {
                        CommOptLst.Clear();
                    }
                }
            }
        }

        private async void LoadOpTranComp() {
            if (ParamInOperateTranDtl != null) {
                int _sectionNo = (__origPageActionType == ActionType.CONTINUE) ? ParamInOperateTranDtl.wLastSectionNo : OperateTranDtl.wSectionNo ?? 0;
                var rt = new GetOperateTranCompLstRt() { pOperateTranRID = ParamInOperateTranDtl.wOperateTranRID, pOperateTranDtlRID = ParamInOperateTranDtl.RowID, pSectionNo = _sectionNo, bSort = "|wUpdDt_DESC|" };
                var rp = await __repositoryDb.GetOperateTranCompLst(rt);
                if (rp.msg != "OK") {
                    ShowMessage(DialogType.Error, rp.msg);
                    return;
                } else {
                    if (rp.wRecordCount > 0) {
                        OperateTranCompLst = new ObservableCollection<GetOperateTranCompLstResult>(rp.wLst);
                        foreach (var item in OperateTranCompLst) {
                            item.wRatioWithNull = item.wRatio;
                        }
                    } else {
                        if (OperateTranCompLst != null) {
                            OperateTranCompLst.Clear();
                        }
                    }

                    if (__origPageActionType == ActionType.CONTINUE || __origPageActionType == ActionType.EDIT) {
                        ObservableCollection<GetOperateTranCompLstResult> _newOperateTranCompLst = new ObservableCollection<GetOperateTranCompLstResult>();
                        OrgOperateTranCompLst.Clear();
                        foreach (GetOperateTranCompLstResult obj in OperateTranCompLst) {
                            _newOperateTranCompLst.Add(new GetOperateTranCompLstResult() {
                                RowID = 0,
                                wOperateTranRID = obj.wOperateTranRID,
                                wOperateTranDtlRID = obj.wOperateTranDtlRID,
                                wOperateCompRID = obj.wOperateCompRID,
                                wRatio = obj.wRatio,
                                wRatioWithNull = obj.wRatio,
                                wCommRate = obj.wCommRate,
                                wCName = obj.wCName,
                                wIsOutside = obj.wIsOutside,
                                wFromApp = obj.wFromApp,
                                wLock = obj.wLock,
                                wAgentCodeInBid = obj.wAgentCodeInBid,
                                wCompGroup = obj.wCompGroup,
                                wUpdBy = obj.wUpdBy,
                                wUpdDt = obj.wUpdDt,
                                wSectionNo = obj.wSectionNo
                            });

                            OrgOperateTranCompLst.Add(new GetOperateTranCompLstResult() {
                                wOperateCompRID = obj.wOperateCompRID,
                                wRatio = obj.wRatio,
                                wRatioWithNull = obj.wRatio
                            });
                        }
                        OperateTranCompLst = _newOperateTranCompLst;
                    }
                    RaisePropertyChanged("PercentageTotalVal");

                }
            }

            LoadOperateTranSite();
        }

        private async void LoadOpTranCustHis() {
            if (OperateTranDtl != null) {
                var rt = new GetOperateTranCustHisLstRt() { pOperateTranRID = OperateTranDtl.wOperateTranRID, bSort = string.Empty };
                var rp = await __repositoryDb.GetOperateTranCustHisLst(rt);
                if (rp.msg != "OK") {
                    ShowMessage(DialogType.Error, rp.msg);
                    return;
                } else {
                    if (rp.wRecordCount > 0) {
                        OperateTranCustHisLst = new ObservableCollection<GetOperateTranCustHisLstResult>(rp.wLst);
                    } else {
                        if (OperateTranCustHisLst != null) {
                            OperateTranCustHisLst.Clear();
                        }
                    }
                }
            }
        }

        //private async void LoadPhotoList() {

        //    if (PageActionType == ActionType.INSERT) {

        //        PhotoRt = new GetDocumentByCategoryTypeResult() {
        //            wType = "OperateTranDtl",
        //            wRefTable = "OperateTranDtl",
        //            wCategory = "OperateTranDtl",
        //            wCompNo = LoginInfo.wCompNo,
        //            wCageCodeIn = LoginInfo.wCageCodeIn,
        //            wStatus = 'A',
        //            wRefRID = DateTime.Now.Ticks
        //        };
        //        OperateTranDtlPhotoLst.Add(PhotoRt);

        //    } else {
        //        GetDocumentByCategoryTypeRt pRt = new GetDocumentByCategoryTypeRt() { pRefRID = OperateTranDtl.RowID, pCategory = "OperateTranDtl", pType = "OperateTranDtl" };
        //        Base.ViewModel.ViewModelBase _base = new Base.ViewModel.ViewModelBase();
        //        GetDocumentByCategoryTypeRp _rp = await _base.GetDocumentByCategoryTypeAsync(pRt);

        //        if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
        //            OperateTranDtlPhotoLst = new ObservableCollection<GetDocumentByCategoryTypeResult>(_rp.wLst);

        //        } else if (_rp.msg != "OK") {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

        //        }
        //    }

        //}
        //private async void LoadOpTranIOU() {
        //    var rt = new GetOperateTranIOULstRt() { pOperateTranDtlRID = ParamInOperateTranDtl.RowID, bSort = string.Empty };
        //    var rp = await __repositoryDb.GetOperateTranIOULst(rt);
        //    if (rp.msg != "OK") {
        //        ShowMessage(DialogType.Error, rp.msg);
        //        return;
        //    } else {
        //        if (rp.wRecordCount > 0) {
        //            OperateTranIOULst = new ObservableCollection<GetOperateTranIOULstResult>(rp.wLst);
        //        } else {
        //            if (OperateTranIOULst != null) {
        //                OperateTranIOULst.Clear();
        //            }
        //        }
        //    }
        //}

        private async void LoadOpTranDtlPhoto() {
            var rt = new GetOperateTranDtlPhotoLstRt() { pOperateTranDtlRID = PageActionType == ActionType.EDIT ? ParamInOperateTranDtl.RowID : -1 };
            var rp = await __repositoryDb.GetOperateTranDtlPhotoLst(rt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    Base.ViewModel.ViewModelBase _base = new Base.ViewModel.ViewModelBase();

                    for (int i = 0; i < rp.wLst.Count(); i++) {
                        OperateDbService.GetDocumentByCategoryTypeRp _getDocumentByCategoryTypeList = await __repositoryDb.GetDocumentByCategoryType(new OperateDbService.GetDocumentByCategoryTypeRt() { pRefRID = rp.wLst[i].RowID, pCategory = "OPERATETRANDTL", pType = FileType.PHOTO.ToString() });
                        if (_getDocumentByCategoryTypeList != null && _getDocumentByCategoryTypeList.wLst.Count() > 0) {
                            rp.wLst.Where(r => r.RowID == rp.wLst[i].RowID).ToList().ForEach(r => r.wFileDataByte = _getDocumentByCategoryTypeList.wLst.Where(s => s.wRefRID == r.RowID).Select(s => s.wFileDataByte).FirstOrDefault());
                            rp.wLst.Where(r => r.RowID == rp.wLst[i].RowID).ToList().ForEach(r => r.UcOpPhotoViewModel.RowID = _getDocumentByCategoryTypeList.wLst.Where(s => s.wRefRID == r.RowID).Select(s => s.RowID).FirstOrDefault());

                        }

                    }
                    OperateTranDtlPhotoLst = new ObservableCollection<GetOperateTranDtlPhotoLstResult>(rp.wLst);
                    foreach (var item in OperateTranDtlPhotoLst) {
                        if (item.wFileDataByte != null) {
                            // _UcPhotoVM = item.UcPhotoViewModel as UcPhotoViewModel;
                            item.UcOpPhotoViewModel.wBytePhotoLst = new List<byte[]>();
                            item.UcOpPhotoViewModel.wBytePhotoLst.Add(item.wFileDataByte);
                            item.UcOpPhotoViewModel.wFileType = FileType.PHOTO.ToString();
                            item.UcOpPhotoViewModel.wRefRID = item.RowID;

                        }
                    }

                    OriginalOperateTranDtlPhotoLst = (
                            from o in OperateTranDtlPhotoLst
                            select new OperateDbService.GetDocumentResult() {
                                RowID = o.UcOpPhotoViewModel.RowID,
                                wCategory = "OPERATETRANDTL",
                                wType = FileType.PHOTO.ToString(),
                                wStatus = o.wStatus
                            }).ToList();

                } else {
                    if (OperateTranDtlPhotoLst != null) {
                        OperateTranDtlPhotoLst.Clear();
                    }
                }
            }
            //LoadOpTranComp();
        }

        private async void LoadRollTranDtlByOperateTranDtlRID(string pOperateTranRefNo) {
            var rt = new GetRollTranDtlByOperateTranDtlRIDRt() { pOperateTranRefNo = pOperateTranRefNo };
            var rp = await __repositoryDb.OP_GetRollTranDtlByOperateTranDtlRID(rt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    RollTranDtlByOperateTranDtlRIDLst = new ObservableCollection<OP_GetRollTranDtlByOperateTranDtlRIDResult>(rp.wLst);
                } else {
                    if (RollTranDtlByOperateTranDtlRIDLst != null) {
                        RollTranDtlByOperateTranDtlRIDLst.Clear();
                    }
                }
            }


        }

        private async void LoadOperateTranSettleDtlByOperateTranRID(long pOperateTranRID) {
            GetOperateTranSettleDtlByOperateTranRIDRt rt = new GetOperateTranSettleDtlByOperateTranRIDRt() { pOperateTranRID = pOperateTranRID };
            var rp = await __repositoryDb.GetOperateTranSettleDtlByOperateTranRID(rt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    OperateTranSettleDtlByOperateTranRIDLst = new ObservableCollection<GetOperateTranSettleDtlByOperateTranRIDResult>(rp.wLst);
                    GetOperateTranSettleDtlByOperateTranRIDResult _operateTranSettleDtl = OperateTranSettleDtlByOperateTranRIDLst.Where(w => w.wType == "CUST" || w.wType == "TEMP_CUST").FirstOrDefault();
                    TxtAgentComm = (_operateTranSettleDtl == null) ? string.Empty : (Lang.wAgentComm + ":" + ((_operateTranSettleDtl.wCommissionHKD_Total ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT10k));
                    TxtAgentSalary = (_operateTranSettleDtl == null) ? string.Empty : (Lang.wAgentSalary + ":" + (((_operateTranSettleDtl.wRealWinLossHKD_Total ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT10k)));
                    OperateTranSettleDtlByOperateTranRIDLst = new ObservableCollection<GetOperateTranSettleDtlByOperateTranRIDResult>(OperateTranSettleDtlByOperateTranRIDLst.Where(w => string.IsNullOrEmpty(w.wType)));
                    if (_operateTranSettleDtl != null && _operateTranSettleDtl.wType == "TEMP_CUST") {
                        VisTxtTempSettle = Visibility.Visible;
                    } else {
                        VisTxtTempSettle = Visibility.Collapsed;
                    }
                } else {
                    TxtAgentComm = "";
                    TxtAgentSalary = "";
                    if (OperateTranSettleDtlByOperateTranRIDLst != null) {
                        OperateTranSettleDtlByOperateTranRIDLst.Clear();
                    }
                }
            }
        }

        private async void LoadOperateTranByRefNo(string pRefNo) {
            var _rt = new GetOperateTranByRefNoRt() { pRefNo = pRefNo };
            var _rp = await __repositoryDb.GetOperateTranByRefNo(_rt);
            if (_rp.msg != "OK") {
                ShowMessage(DialogType.Error, _rp.msg);
                return;
            } else {
                if (_rp.wRecordCount > 0) {
                    GetOperateTranByRefNoResult _result = _rp.wLst.FirstOrDefault();
                    GetOperateTranCustHisLstResult _CustHisResult = new GetOperateTranCustHisLstResult();
                    _CustHisResult.RowID = 0;
                    _CustHisResult.wUpdBy = 0;
                    _CustHisResult.wUpdDt = DateTime.Now;
                    _CustHisResult.wOperateTranRID = _result.RowID;
                    _CustHisResult.wOperateTranDate = _result.wDate;
                    _CustHisResult.wCapitalHKD = _result.wCapitalHKD;
                    _CustHisResult.wRollingHKD = _result.wRollingHKD;
                    _CustHisResult.wWinLossHKD = _result.wWinLossHKD;
                    _CustHisResult.wAddCapital = _result.wAddCapital;
                    AddCustRecordHis(_CustHisResult);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        private void LoadFollowStaffData() {
            try {
                IsBusy = true;
                GetOperateTranStaffRt _pRt = new GetOperateTranStaffRt() { pOperateTranDtlRID = OperateTranDtl.RowID, pOpLocationGrpRID = OperateTranDtl.wLocationGrpRid, pIsCheck = true };
                GetOperateTranStaffRp _a = __repositoryDb.GetOperateTranStaffForOperateTran(_pRt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        FollowStaffLst = new ObservableCollection<GetOperateTranStaffResult>(_a.wLst);
                        __IsFollowStaffInGrp = _a.wIsInGrp;
                    } else {
                        if (FollowStaffLst != null) {
                            FollowStaffLst.Clear();
                            __IsFollowStaffInGrp = false;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadOperateTableHis(long pOperateTranRID) {
            try {
                IsBusyCtrlOperateTableHis = true;
                GetOperateTableHisListRt _rt = new GetOperateTableHisListRt() { pOperateTranRID = pOperateTranRID };
                GetOperateTableHisListRp _rp = await __repositoryDb.GetOperateTableHisList(_rt);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, _rp.msg);
                    return;
                } else {
                    if (_rp.wRecordCount > 0) {
                        OperateTableHisLst = new ObservableCollection<GetOperateTableHisListResult>(_rp.wLst);
                    } else {
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusyCtrlOperateTableHis = false;
            }

        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                UcCustomerVM.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
                OperateTranDtl.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
            }
        }

        private void UcAgentIntroducerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                OperateTranDtl.wIntroducer = _UcAgentIntroducerVM.wAgentCodeIn;
            }
        }

        private void OnShowAgentRemarkCommand() {
            ModelBase _param = new ModelBase();
            if (CreatePopup(typeof(View.Popup.PopupOperateCompShareLstView).Module.Name, typeof(View.Popup.PopupOperateCompShareLstView).FullName, "", _param, true, ActionType.NONE, false)) {
                _UcAgentIntroducerVM.wAgentCodeIn = _param.bAgentCodeIn;
            }
        }

        private async void SaveData() {

            if (__isOperateSettle == "Y") {
                OperateTranDtl.wStatusOperate = "11";// 已結算
                __isOperateSettle = "N";
            }
            if (VisAddSpecialCapital == Visibility.Visible) {//2017-07-14續場的時候可以加本金
                OperateTranDtl.wCurSectionCapital = (OperateTranDtl.wCurSectionCapital ?? 0) + (TxtAddSpecialCapital ?? 0);
                //TxtCurSectionOrgCapital = (OperateTranDtl.wCurSectionOrgCapital ?? 0) + (TxtAddSpecialCapital ?? 0);
                OperateTranDtl.wCurSectionOrgCapital = (TxtCurSectionOrgCapital ?? 0) + (TxtAddSpecialCapital ?? 0);
                OperateTranDtl.wCurSectionCompCapital = (OperateTranDtl.wCurSectionCompCapital ?? 0) + (TxtAddSpecialCapital ?? 0);
            }
            OperateTranDtl.wUpdBy = base.UpdateUserRid ?? 0;
            OperateTranDtl.wUpdDt = DateTime.UtcNow.AddHours(8);
            OperateTranDtl.wRefNoOutside = "";
            OperateTranDtl.wMultiplyOutside = 0;
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                OperateTranDtl.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                OperateTranDtl.wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay;
                OperateTranDtl.wAgentCName = UcAgentVM.wAgentCName;
            } else {
                OperateTranDtl.wAgentCodeIn = "";
                OperateTranDtl.wAgentCode_Display = "";
                OperateTranDtl.wAgentCName = "";
            }
            OperateTranDtl.wCustomerRID = UcCustomerVM.wCustomerRID;
            OperateTranDtl.wCustCName = UcCustomerVM.wCustCName;
            OperateTranDtl.wCustNickName = UcCustomerVM.wCustNickName;
            OperateTranDtl.wGameSiteName = UcGameSiteVM.GameSiteData.wTitleField;// GameSiteLst.Where(s => s.wCodeField == OperateTranDtl.wGameSite).Select(p => p.wTitleField).FirstOrDefault();
            OperateTranDtl.wIntroducer = UcAgentIntroducerVM.wAgentCodeIn;
            OperateTranDtl.wIntroducerAgentCode_Display = UcAgentIntroducerVM.wAgentCode_DisPlay;
            if (VisSecondCurr == false) {
                OperateTranDtl.wCapitalCurrCode = OperateTranDtl.wCustCurrCode;
                OperateTranDtl.wCapitalFxRate = 1;
                OperateTranDtl.wCapitalFxRateDiv = 1;
            }

            if (OperateTranDtl.wStatusOperate == "2") {
                OperateTranDtl.wOpenBalance = OperateTranDtl.wCurSectionCapital;
            }
            OperateTranDtl.wWinLoss = TxtWinLose;
            OperateTranDtl.wCurSectionWinLoss = TxtCurSectionWinLoss ?? 0;
            OperateTranDtl.wCommDay = OperateTranDtl.wCommType == "6" ? OperateTranDtl.wCommDay : null;

            List<GetOperateTranCompLstResult> _operateTranCompLst = OperateTranCompLst.Where(q => q.wRatio > 0).ToList();
            foreach (GetOperateTranCompLstResult _data in _operateTranCompLst) {
                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                _data.wUpdBy = base.UpdateUserRid ?? 0;
            }

            if (__origPageActionType == ActionType.CONTINUE && _operateTranCompLst != null && _operateTranCompLst.Count > 0) {
                _operateTranCompLst.ForEach(r => r.wSectionNo = 1);
            }

            if (OperateTranCustHisLst != null) {//發現sp：eOperateTranInsertUpdate是先刪除所有再重新插入數據，所以這裡先的RowID要都傳0
                OperateTranCustHisLst.ToList().ForEach(o => o.RowID = 0);
            }
            __statusOperate = OperateTranDtl.wStatusOperate;

            var rt = new ActionOperateRt() {
                bMainCompNo = LoginInfo.wCompMainNo,
                pCompMainNo = LoginInfo.wCompMainNo,
                pCompNo = LoginInfo.wCompNo,
                bUserLineGrp = LoginInfo.wLineGrp,
                pIsOutside = "N",
                pOperateTranDtl = OperateTranDtl,
                pOperateTranCompLst = _operateTranCompLst == null ? null : _operateTranCompLst.ToArray(),
                pOperateTranIOULst = new GetOperateTranIOULstResult[] { },
                pOperateTranCustHisLst = OperateTranCustHisLst == null ? null : OperateTranCustHisLst.ToArray()
            };

            if ((OperateTranTirpLst_Org != null && OperateTranTirpLst_Org.Count > 0 && (OperateTranTirpLst == null || OperateTranTirpLst.Count == 0))
                || !string.IsNullOrWhiteSpace(BindingRefNo)) {
                rt.pOperateTranTrip = new OperateTranTripModel { wOperateRefNo = BindingRefNo, wStatus = string.IsNullOrWhiteSpace(BindingRefNo) ? "T" : "A", wUpdBy = base.UpdateUserRid ?? 0 };
            }

            IsBusy = true;
            ActionOperateRp _rp = null;
            try {
                _rp = await __repositoryDb.ActionOperate(rt);
            } finally {
                IsBusy = false;
            }
            if (SysInfo.IsOK(_rp.msg)) {
                SavePhotoFile(_rp.wDtlRID);
                SaveFaceProcessData(_rp.wDtlRID);
                SaveCustomerMapping();
                SaveCustPhoto(_rp.wDtlRID, _rp.wOpeateTranDtlResult.wRefNo);
                //這里改為自動發送SMS的原因是怕造假,場面狀態要為確認的才發，不是確認要到場面-->場面管理那邊確認，並且dbo.mSysTable 的 wItemCode='IS_OPERATESMS_SEND_BY_PLACE' 為 'Y'才發
                //admin mode做的任何修改都不發SMS
                if (_rp.wOpeateTranDtlResult != null && _rp.wOpeateTranDtlResult.wStatusPlace == "2" && OperateTranDtl.wIsAdminMode != "Y") {
                    //if (__statusOperate == "5" && (OperateTranDtl.wCapitalTemp ?? 0) <= 0) {
                    //    //因為發現如果是加彩確認之後，再入界面修改任何地方都會發SMS，所以改為有加彩金額並且確認才發SMS
                    //} else {
                    //    SendSMS(_rp.wOpeateTranDtlResult);
                    //}
                    SendSMS(_rp.wOpeateTranDtlResult);//OP#35622(Related OP#34824)，營運管理加彩SMS條件修改，營運管理 非場面確認場館 要求加彩金額為0時仍然發送 營運加彩SMS
                }
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                //if (__origPageActionType == ActionType.CONTINUE) {//2017-07-14續場的時候可以加本金，如果操作失敗的話要減回
                //    OperateTranDtl.wCurSectionCapital = (OperateTranDtl.wCurSectionCapital ?? 0) - (TxtAddSpecialCapital ?? 0);
                //    OperateTranDtl.wCurSectionOrgCapital = (OperateTranDtl.wCurSectionOrgCapital ?? 0) - (TxtAddSpecialCapital ?? 0);
                //}
                ShowMessage(DialogType.Error, _rp.msg);
            }



        }

        private async void SavePhotoFile(long? OperateTranDtlRID) {
            try {

                if ((OriginalOperateTranDtlPhotoLst == null || OriginalOperateTranDtlPhotoLst.Count <= 0) && (OperateTranDtlPhotoLst == null || OperateTranDtlPhotoLst.Count() <= 0))
                    return;

                int i = 0;
                Base.ViewModel.ViewModelBase _base = new Base.ViewModel.ViewModelBase();
                OperateDbService.SetDocumentRt _setDocumentRt = new OperateDbService.SetDocumentRt();


                char _actionType;
                if (_isPhotoEdit) {
                    _actionType = 'I';
                } else {
                    _actionType = 'U';
                }


                foreach (var item in OperateTranDtlPhotoLst) {
                    item.wOperateTranDtlRID = OperateTranDtlRID ?? 0;
                    item.wSeqNo = i;
                    item.wUpdBy = base.UpdateUserRid ?? 0;
                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                    item.wStatus = 'O';
                    i++;
                }

                SetOperateTranDtlPhotoRt _setOperateTranDtlPhotoRt = new SetOperateTranDtlPhotoRt() { pPhotoDtlList = OperateTranDtlPhotoLst.OrderBy(r => r.RowID).ToArray(), pActionType = _actionType, pMainCompNo = LoginInfo.wCompNo };

                if (OriginalOperateTranDtlPhotoLst.Count > 0 && OperateTranDtlPhotoLst.Count <= 0) {
                    _actionType = 'D';

                    GetOperateTranDtlPhotoLstResult[] _getOperateTranDtlPhotoLst = (
                                from o in OperateTranDtlLst
                                select new GetOperateTranDtlPhotoLstResult() {
                                    wOperateTranDtlRID = o.RowID,
                                    wStatus = 'O',
                                    wUpdBy = base.UpdateUserRid ?? 0,
                                    wUpdDt = DateTime.UtcNow.AddHours(8)
                                }).ToArray();

                    _setOperateTranDtlPhotoRt = new SetOperateTranDtlPhotoRt() { pPhotoDtlList = _getOperateTranDtlPhotoLst, pActionType = _actionType, pMainCompNo = LoginInfo.wCompNo };
                }

                SetOperateTranDtlPhotoRp _setOperateTranDtlPhotoRp = await __repositoryDb.SetOperateTranDtlPhoto(_setOperateTranDtlPhotoRt);

                if (_isPhotoEdit) {
                    if (_setOperateTranDtlPhotoRp.wLst != null && _setOperateTranDtlPhotoRp.wLst.Count() > 0) {

                        //DeletePhotos
                        if (OriginalOperateTranDtlPhotoLst != null && OriginalOperateTranDtlPhotoLst.Count() > 0 && OriginalOperateTranDtlPhotoLst[0].RowID > 0) {
                            _setDocumentRt = new OperateDbService.SetDocumentRt() {
                                pDocumentModel = OriginalOperateTranDtlPhotoLst.ToArray(),
                                bActionType = 'D',
                                bMainCompNo = LoginInfo.wCompMainNo
                            };
                            __repositoryDb.SetDocument(_setDocumentRt);
                        }

                        //SavePhotos
                        OperateTranDtlPhotoLst.ToList().ForEach(r => r.RowID = _setOperateTranDtlPhotoRp.wLst.Where(s => s.wSeqNo == r.wSeqNo).Select(s => s.RowID).FirstOrDefault() ?? 0);
                        for (int num = 0; num < OperateTranDtlPhotoLst.Count(); num++) {

                            UserControls.UcOpPhotoViewModel _ucPhotoViewModel = OperateTranDtlPhotoLst[num].UcOpPhotoViewModel as UserControls.UcOpPhotoViewModel;
                            _ucPhotoViewModel.wFileType = FileType.PHOTO.ToString();
                            _ucPhotoViewModel.wCategory = "OPERATETRANDTL";
                            _ucPhotoViewModel.wRefTable = "EOPERATETRANDTLPHOTO";
                            _ucPhotoViewModel.SaveFile(OperateTranDtlPhotoLst[num].RowID.ToString(), OperateTranDtlPhotoLst[num].wUpdBy);
                        }
                    }
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.txtRouteList + " " + Utils.GetExceptionMsg(_ex));
            }
        }

        //20170914 Task #37423 營運客人相片處理 
        private async void SaveCustPhoto(long? pDtlRID, string pRefNo) {
            if (pDtlRID <= 0 || OperateCustPhotoDtlLst == null || OperateCustPhotoDtlLst.Where(r => r.wCategory == "CUSTOMER" && r.wType == "PHOTO").Count() <= 0) {
                return;
            }

            try {
                List<DetectFaceModel> _modelLst = new List<DetectFaceModel>();
                foreach (byte[] _fileDataByte in OperateCustPhotoDtlLst.Where(r => r.wCategory == "CUSTOMER" && r.wType == "PHOTO").Select(r => r.wFileDataByte).ToList()) {
                    System.Drawing.Image _image = Utils.GetImageFrmByte(_fileDataByte);
                    System.Drawing.Image _newImage = Utils.ScaleImage(_image, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE);
                    byte[] _result = Utils.ImageToByteArray(_newImage);
                    System.Drawing.Size _imageSize = Utils.GetImageSize(_result);
                    DetectFaceModel _model = new DetectFaceModel() {
                        image_byte_array = _result,
                        image_width = _imageSize.Width,
                        image_height = _imageSize.Height,
                        max_image_size = 300
                    };
                    _modelLst.Add(_model);
                }

                List<OpFaceModel> _faceLst = new List<OpFaceModel>();
                SetOperateTranCustFaceRt _rt = new SetOperateTranCustFaceRt();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pDetectFaceModelLst = _modelLst.ToArray();
                _rt.pRefNo = pRefNo;
                _rt.pOperateTranDtlRID = pDtlRID;

                OnlyMsgRp _detectRp = await __repositoryDb.SetOperateTranCustFace(_rt);
                if (_detectRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _detectRp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }

        }
        //新增時保存Face圖
        private async void SaveFaceProcessData(long? pDtlRID) {
            if (__opFaceLst != null && __opFaceLst.Count > 0) {
                SetOperateTranFaceRt _rt = new SetOperateTranFaceRt() { pOperateTranDtlRID = pDtlRID ?? 0, pFaceData = __opFaceLst.ToArray() };
                OnlyMsgRp _rp = await __repositoryDb.SetOperateTranFace(_rt);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

        }

        private async void SaveCustomerMapping() {
            if (__customerMappingByCustRIDLst != null && __customerMappingByCustRIDLst.Where(r => r.wCustomerRID == OperateTranDtl.wCustomerRID && r.wCustomerRID != r.wMappingCustRID && (r.RecordState == "I" || r.RecordState == "D")).Count() > 0) {
                GetCustomerMappingByCustRIDResult[] _lst = (from o in __customerMappingByCustRIDLst
                                                            where o.wCustomerRID != o.wMappingCustRID && (o.RecordState == "I" || o.RecordState == "D")
                                                            select new GetCustomerMappingByCustRIDResult {
                                                                RowID = o.RowID,
                                                                wCustomerRID = o.wCustomerRID,
                                                                wMappingCustRID = o.wMappingCustRID,
                                                                wUpdBy = o.wUpdBy,
                                                                wUpdDt = o.wUpdDt,
                                                                RecordState = o.RecordState
                                                            }).ToArray();
                SetCustomerMappingRt _rt = new SetCustomerMappingRt() { pLst = _lst, bMainCompNo = LoginInfo.wCompNo };
                OperateDbService.OnlyMsgRp _rp = await __repositoryDb.SetCustomerMapping(_rt);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private void SendSMS(GetOperateTranDtlResult pResult) {
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算
            string _smsType = "";

            //佔成修改的營運公司列表
            switch (__statusOperate) {
                case "2":
                    if (__statusOperate != __preStatusOperate) {
                        if (PageActionType == ActionType.CONTINUE) {
                            _smsType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                        } else {
                            _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                        }
                    }
                    break;
                case "5":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    break;

                case "6":
                    if (PageActionType == ActionType.CONTINUE) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    } else {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    }
                    break;
            }

            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            if (!string.IsNullOrEmpty(_smsType)) {
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                _smsModel.SMSType = _smsType;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pResult.RowID;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                _smsModel.pSectionNo = pResult.wLastSectionNo;
                _smsModelList.Add(_smsModel);
            }


            //1.佔成改變TEMPLATE 是跟原來的...跟開場SMS 一樣的但在最頂加一條叫[更正]
            //2.只有佔成有改變的營運公司才需要收...不變的公司...不用收...來貨人 & SMS的管理層也需要收
            //3.開場之後修改佔成才發SMS(admin mode修改是不發的)，其實這裡只有續場的修改佔成的時候才會發
            List<long> _operateCompChgIDLst = null;
            List<long> _operateDelCompRIDLst = null;
            //2017.6.26 修成的sms暫時不發送
            //if ((pResult.wSeqNo == 1 && __statusOperate != "1" && __statusOperate != "2") || pResult.wSeqNo > 1) {
            //    List<GetOperateTranCompLstResult> _newOperateTranCompLst = OperateTranCompLst.Where(q => q.wRatio > 0).ToList();
            //    if (_newOperateTranCompLst != null && _newOperateTranCompLst.Count > 0) {
            //        _operateCompChgIDLst = new List<long>();
            //        //修改了佔成，需要發SMS
            //        foreach (GetOperateTranCompLstResult _tempResult in _newOperateTranCompLst) {
            //            GetOperateTranCompLstResult _orgResult = OrgOperateTranCompLst.Where(s => s.wOperateCompRID == _tempResult.wOperateCompRID).FirstOrDefault();
            //            if (_orgResult == null || _orgResult.wRatio != _tempResult.wRatio) {
            //                _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
            //            }
            //        }
            //    }
            //    //2017.2.20,admin mode是不發SMS了,所以去掉佔成的營運公司發SMS的情況不存在，所以不需要發
            //    ////添加去掉佔成的營運公司
            //    //if (OrgOperateTranCompLst != null && OrgOperateTranCompLst.Count > 0) {
            //    //    if (_operateCompChgIDLst == null) {
            //    //        _operateCompChgIDLst = new List<long>();
            //    //    }
            //    //    _operateDelCompRIDLst = new List<long>();
            //    //    foreach (GetOperateTranCompLstResult _tempResult in OrgOperateTranCompLst) {
            //    //        if (_newOperateTranCompLst != null && _newOperateTranCompLst.Count > 0) {
            //    //            GetOperateTranCompLstResult _newResult = _newOperateTranCompLst.Where(s => s.wOperateCompRID == _tempResult.wOperateCompRID).FirstOrDefault();
            //    //            if (_newResult == null) {
            //    //                //續場發SMS的時候不需要考慮刪除佔成的營運公司
            //    //                if (__origPageActionType != ActionType.CONTINUE) {
            //    //                    _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
            //    //                    _operateDelCompRIDLst.Add(_tempResult.wOperateCompRID);
            //    //                }
            //    //            }
            //    //        } else {
            //    //            //續場發SMS的時候不需要考慮刪除佔成的營運公司
            //    //            if (__origPageActionType != ActionType.CONTINUE) {
            //    //                _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
            //    //                _operateDelCompRIDLst.Add(_tempResult.wOperateCompRID);
            //    //            }
            //    //        }
            //    //    }
            //    //}

            //    if (_operateCompChgIDLst != null && _operateCompChgIDLst.Count > 0) {
            //        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            //        _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            //        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_UPRATIO;
            //        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            //        _smsModel.ActionType = 'I';
            //        _smsModel.RowID = pResult.RowID;
            //        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            //        _smsModel.pSectionNo = pResult.wLastSectionNo;
            //        _smsModelList.Add(_smsModel);
            //    }
            //}

            if (_smsModelList != null && _smsModelList.Count > 0) {
                SendSMSOperateDb(_smsModelList, false, _operateCompChgIDLst, _operateDelCompRIDLst);
            }
        }

        private void OnRouteList() {
            if (OperateTranDtl != null) {
                if (String.IsNullOrEmpty(OperateTranDtl.wGunterLogin) || String.IsNullOrEmpty(OperateTranDtl.wGunterPassword)) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoMissingGunter);
                    return;
                }

                CreatePopup(typeof(View.Popup.PopupRouteLstView), "", new ModelBase() {
                    bRt = new GetRouteListRt() {
                        pUserID = OperateTranDtl.wGunterLogin,
                        pPassword = OperateTranDtl.wGunterPassword
                    }
                }, false);
            }

        }

        private void OnShowSecondCurrCommand() {
            VisSecondCurr = !VisSecondCurr;
            if (VisSecondCurr == true) {
                if (OperateTranDtl != null) {
                    OperateTranDtl.wCapitalCurrCode = OperateTranDtl.wCustCurrCode;
                    OperateTranDtl.wCapitalFxRate = 1;
                    OperateTranDtl.wCapitalFxRateDiv = 1;
                    OperateTranDtl.wCapitalToCompFxRate = 1;
                    OperateTranDtl.wCapitalToCompFxRateDiv = 1;
                }
            }
        }

        private void OnAddRatioCommand() {
            if (OperateTranDtl != null) {
                //PopupByOperateItem _popup = new PopupByOperateItem(string.IsNullOrEmpty(_data.wRefNoOutside) ? "Y" : "N");
                //_popup._type = "OperateTranComp";
                //_popup._preLoadOperateTranComp = ddsOperateTranComp.DataView.Cast<vwOperateTranComp>().ToList();
                //_popup.Closed += popupOperateTranComp_Closed;
                //_popup.Show();
                //_popup.SetDisplayItem();
                //if (sender == this.btnSave) {
                //    _popup.ShowMessageForFullFillRatio();
                //}
                ObservableCollection<GetOperateCompLstResult> _selectedOperateCompLstResult = new ObservableCollection<GetOperateCompLstResult>();
                EditOperateTranCompMessage _param = new EditOperateTranCompMessage() { bData = OperateTranCompLst, bRefNo = string.IsNullOrEmpty(OperateTranDtl.wRefNoOutside) ? "Y" : "N", RtnOperateCompLstResult = _selectedOperateCompLstResult };
                if (CreatePopup(typeof(View.Popup.PopupByOperateItemView).Module.Name, typeof(View.Popup.PopupByOperateItemView).FullName, "", _param, true, _param.bActionType, false)) {
                    long _pOperateTranRID;
                    long _pOperateTranDtlRID;
                    if (OperateTranDtl == null || __origPageActionType == ActionType.INSERT) {
                        _pOperateTranRID = 0;
                        _pOperateTranDtlRID = 0;
                    } else {
                        _pOperateTranRID = OperateTranDtl.wOperateTranRID;
                        _pOperateTranDtlRID = OperateTranDtl.RowID;
                    }

                    List<GetOperateTranCompLstResult> _originalOperateTranCompLstResult = new List<GetOperateTranCompLstResult>();
                    List<GetOperateTranCompLstResult> _newOperateTranCompLstResult = new List<GetOperateTranCompLstResult>();
                    decimal _tmpRatio = 0;
                    decimal _compCommRate = 2.2M;
                    _originalOperateTranCompLstResult = OperateTranCompLst.ToList();

                    long[] _fromAppComp = _originalOperateTranCompLstResult.Where(q => !q.wCanEditRatio).Select(q => q.wOperateCompRID).Distinct().ToArray();
                    if (_fromAppComp.Count() > 0) {
                        _selectedOperateCompLstResult = new ObservableCollection<GetOperateCompLstResult>(_selectedOperateCompLstResult.Where(q => !_fromAppComp.Contains(q.RowID)).ToList());
                    }

                    foreach (GetOperateCompLstResult _data in _selectedOperateCompLstResult) {
                        _tmpRatio = 0;
                        //營運公司佣金率默認 From  RollsMary.dbo.mSysTable  WHERE wItemCode = 'OPERATE_COMPCOMMRATE'
                        _compCommRate = LoginInfo.wOperateCompCommRate;

                        //OP#36187, B數時 佔成佣金率都預設是2.75
                        if (OperateTranDtl.wCommType == "7") {
                            _compCommRate = 2.75M;
                        }

                        //即結:  佣金率 2.4, 月結 自己館:  1.9  其他館: 1.8        2017-07-07公司新增佔成的時候佣金率不需要根據天數去判斷
                        //if (OperateTranDtl.wCommType == "1" || OperateTranDtl.wCommType == "3") {
                        //    _compCommRate = GetNewCompanyRate();
                        //}
                        foreach (GetOperateTranCompLstResult _obj in _originalOperateTranCompLstResult) {
                            if (_data.RowID == _obj.wOperateCompRID) {
                                _tmpRatio = _obj.wRatio;
                            }
                        }

                        //2017-07-07公司新增佔成的時候佣金率不需要根據天數去判斷
                        //if (OperateTranDtl.wPlayType != null) {
                        //    if (OperateTranDtl.wPlayType == "TEL" && _data.wIsMainComp == 'Y') {
                        //        _compCommRate = 2.2M;
                        //    }
                        //}

                        _newOperateTranCompLstResult.Add(new GetOperateTranCompLstResult() {
                            wOperateTranRID = _pOperateTranRID,
                            wOperateTranDtlRID = _pOperateTranDtlRID,
                            wOperateCompRID = _data.RowID,
                            wRatio = _tmpRatio,
                            wRatioWithNull = _tmpRatio,
                            wCName = _data.wCompCName,
                            wCommRate = _compCommRate,
                            wIsOutside = _data.wIsOutside,
                            wFromApp = false,
                            wCredit = _data.wIsOutside,
                            wCreditBalHKD = _data.wCreditBalHKD,
                            wCompGroup = _data.wCompGroup,
                            wLock = 'N',
                            wIsMainComp = _data.wIsMainComp,
                            wSectionNo = OperateTranDtl.wLastSectionNo
                        });
                    }

                    _originalOperateTranCompLstResult = OperateTranCompLst.Where(q => q.wCanEditRatio).ToList();
                    foreach (GetOperateTranCompLstResult _obj in _originalOperateTranCompLstResult) {
                        OperateTranCompLst.Remove(_obj);
                    }
                    foreach (GetOperateTranCompLstResult _obj in _newOperateTranCompLstResult) {
                        OperateTranCompLst.Add(_obj);
                    }
                }
                OnTextLostFocusCommand();
            }
        }

        private void OnGameSettleCommand() {
            if (OperateTranDtl != null && OperateTranDtl.RowID > 0) {
                if (OperateTranDtl.wStatusOperate == "11" && OperateTranDtl.wIsAdminMode == "N") {
                    ShowMessage(DialogType.Information, Lang.txtSettleStatusSettled);
                } else {
                    if (CreatePopup(typeof(View.Popup.PopupOperateSettleView), "", new ModelBase() {
                        bRt = new EOperateSettleProcessRt() {
                            bMainCompNo = LoginInfo.wCompMainNo,
                            pCompNo = LoginInfo.wCompNo,
                            pOperateTranRID = OperateTranDtl.wOperateTranRID,
                            pIsSettle = "Y",
                            pIsReGen = "N",
                            pIsDelete = "N",
                            pUpdBy = UpdateUserRid ?? 0,
                            pIsAdminMode = OperateTranDtl.wIsAdminMode
                        }
                    }, false)) {
                        __isOperateSettle = "Y";
                    }
                }
            }
        }



        //private void OnDeletePhoto(GetOperateTranDtlPhotoLstResult param) {
        //    param.wStatus = 'C';
        //    if (param.wIsNew == "Y") {
        //        OperateTranDtlPhotoLst.Remove(param);
        //    }
        //    OperateTranDtlPhotoLst = new ObservableCollection<GetOperateTranDtlPhotoLstResult>(OperateTranDtlPhotoLst.Where(q => q.wStatus == 'O'));
        //}

        private void OnAddRecordCommand() {
            GetOperateTranCustHisLstResult _OpTranCusHis = new GetOperateTranCustHisLstResult() {
                RowID = 0,
                wOperateTranRID = __origPageActionType == ActionType.INSERT ? 0 : OperateTranDtl.wOperateTranRID,
                wOperateTranDate = DateTime.Now,
                wCapitalHKD = 0,
                wRollingHKD = 0,
                wWinLossHKD = 0,
                wAddCapital = "N",
                wUpdBy = 0,
                wUpdDt = DateTime.Now
            };
            AddCustRecordHis(_OpTranCusHis);
        }

        private void AddCustRecordHis(GetOperateTranCustHisLstResult pOpTranCusHis) {
            if (OperateTranCustHisLst.Count < 5) {
                OperateTranCustHisLst.Add(pOpTranCusHis);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgInfoHistoryRecoedIsFive);
            }
        }

        private void OnDeleteCustHis(GetOperateTranCustHisLstResult pParam) {
            OperateTranCustHisLst.Remove(pParam);
        }

        private void OnCompSiteSelectionChangedData(object param) {
            if (param != null && param is OP_GetOperateGameSiteLstResult) {
                OP_GetOperateGameSiteLstResult _result = param as OP_GetOperateGameSiteLstResult;
                IsEnableNewSite = string.IsNullOrEmpty(_result.wCodeField);
                OperateTranDtl.wGameSite = _result.wCodeField;
                OperateTranDtl.wGameSiteName = _result.wTitleField;
                if (CheckOperateSettleCutOff(_result.wCodeField)) {
                    VisChkIsBPlayCutOff = Visibility.Visible;
                } else {
                    VisChkIsBPlayCutOff = Visibility.Collapsed;
                    if (IsEnableChIsBPlayCutOff == true)
                        OperateTranDtl.wIsBPlayCutOff = 'N';
                }


            }
        }

        private void GameSiteRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<OP_GetOperateGameSiteLstResult>(this, OnCompSiteSelectionChangedData);
        }

        private void OnBtnAdminCommand() {
            if (string.IsNullOrEmpty(LoginInfo.wLineGrp)) {
                SaveData();
            } else {
                if ((OperateTranDtl.wIsAllowSubmitRatio ?? 'N') == 'N') {
                    AdminModeAction();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgCantUseAdminModeWhenUseApps);
                }
            }
        }

        private void OnAdminActionCommand() {
            //如果是已經結束的場次，是不可以進入admin mode的
            if ((OperateTranDtl.wSeqNo != OperateTranDtl.wLastSeqNo || OperateTranDtl.wSectionNo != OperateTranDtl.wLastSectionNo) && __origPageActionType == ActionType.EDIT) {
                ShowMessage(DialogType.Information, Lang.global_msgCantUseAdminModeWhenEndSeqNo);
            } else {
                if (TxtAdminPwd == "#123#" && (OperateTranDtl.wIsAllowSubmitRatio ?? 'N') == 'N') {
                    AdminModeAction();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgCantUseAdminModeWhenUseApps);
                }
            }
        }

        private void OnTextLostFocusCommand() {
            RaisePropertyChanged("PercentageTotalVal");
        }

        private void OnNumWinLoseAndRollingLostFocusCommmand() {
            //2020-02-19黑色的場地WinLoss<0的時候，Rolling可以為0，新玩法來的，用現金交易交收
            if (UcGameSiteVM.GameSiteData.wHaveStaffField == 1 && TxtCurSectionWinLoss < 0 && OperateTranDtl.wCurSectionRolling < Math.Abs(TxtCurSectionWinLoss ?? 0) && !Regex.Split(SysInfo.GetLoginInfoSysParam("OP_ROLLAMT_LOSSAMT_NOT_CHECK_COMPANY", ""), @"\D+").ToList().Contains(OperateTranDtl.wGameSite)) {
                ShowMessage(DialogType.Information, Lang.global_msgErrRollAmtCantLessThanlossAmt);
            }
        }

        private void OnSearchAndAddCommand() {
            LoadOperateTranByRefNo(CustRecentGameRefNo);
        }


        private void OnItemAddCommand() {
            if (OperateTranDtlPhotoLst != null) {
                GetOperateTranDtlPhotoLstResult _rt = new GetOperateTranDtlPhotoLstResult() { wOperateTranDtlRID = OperateTranDtl.RowID };

                // _rt.UcPhotoViewModel = new UcPhotoViewModel(null, "OPERATETRANDTL", "EOPERATETRANDTL", OperateTranDtl.RowID, FileType.PHOTO.ToString());
                _UcOpPhotoVM = _rt.UcOpPhotoViewModel as UserControls.UcOpPhotoViewModel;
                _UcOpPhotoVM.borderThickness = 0;
                //_UcPhotoVM.isVisReadOnly = Visibility.Visible;
                _UcOpPhotoVM.PropertyChanged += _UcPhotoVM_PropertyChanged;

                OnUploadCommand(_UcOpPhotoVM);
                OperateTranDtlPhotoLst.Add(_rt);
                _isPhotoEdit = true;
            }
        }

        private UserControls.UcOpPhotoViewModel OnUploadCommand(UserControls.UcOpPhotoViewModel _uVModel) {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            _fileDialog.Filter = "Image Files|*.jpg;*.jpeg;*.png";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {
                var bi = new BitmapImage();
                //bi.StreamSource = _fileDialog.OpenFile().ReadByte();
                //wPhoto = _fileDialog.OpenFile();

                //FileStream _fs = File.OpenRead(_fileDialog.FileName);
                //byte[] _bytes = new byte[_fs.Length];
                //wPhoto = _bytes;
                //wPhoto.BeginInit();
                var _url = new Uri(_fileDialog.FileName, UriKind.Absolute);
                _uVModel.wPhoto = new BitmapImage(_url);
                byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                _uVModel.wBytePhoto = _bytes;
                _uVModel.wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                _uVModel.wFileExt = Path.GetExtension(_fileDialog.FileName);
                _uVModel.wFileExt = _uVModel.wFileExt.Trim('.');
                _uVModel.NewPhoto = true;

                System.Windows.Controls.Image _image = new System.Windows.Controls.Image();
                _image.Source = _uVModel.wPhoto;
            }
            return _uVModel;
        }

        private void OnItemRemoveCommand(GetOperateTranDtlPhotoLstResult pObj) {
            // pObj.IsDelete = true;

            OperateTranDtlPhotoLst.Remove(pObj);
            _isPhotoEdit = true;

        }

        private void OnAddOperateTableHisCommand() {
            if (OperateTranDtl != null && OperateTranDtl.RowID > 0) {
                if (CreatePopup(typeof(View.Popup.PopupOperateTableHisView), "", new ModelBase() {
                    bRowID = OperateTranDtl.wOperateTranRID,
                    bActionType = ActionType.INSERT
                }, true)) {
                    LoadOperateTableHis(OperateTranDtl.wOperateTranRID);
                }
            }
        }

        private void OnEditOperateTableHisCommand(GetOperateTableHisListResult pRecord) {
            if (OperateTranDtl != null && OperateTranDtl.RowID > 0) {
                if (CreatePopup(typeof(View.Popup.PopupOperateTableHisView), "", new ModelBase() {
                    bRowID = pRecord.RowID,
                    bActionType = ActionType.EDIT
                }, true)) {
                    LoadOperateTableHis(OperateTranDtl.wOperateTranRID);
                }
            }
        }

        private void OnBindOperateRefNoCommand() {
            if (!string.IsNullOrWhiteSpace(InputBindRefNo)) {
                if (!string.IsNullOrWhiteSpace(OperateTranDtl.wRefNo)) {
                    LoadOperateTranTirp(OperateTranDtl.wRefNo, InputBindRefNo, null, "");
                } else {
                    if (!string.IsNullOrWhiteSpace(OperateTranDtl.wCustCurrCode)) {
                        LoadOperateTranTirp("", InputBindRefNo, UcCustomerVM.wCustomerRID, OperateTranDtl.wCustCurrCode);
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgImputCustAndCurr);
                    }
                }
            } else {
                ShowMessage(DialogType.Caution, Lang.msgImputOperateRefNo);
            }
        }

        private void OnCleanBindOperateRefNoCommand() {
            if (OperateTranTirpLst != null) {
                OperateTranTirpLst.Clear();
            }
            BindingRefNo = "";
            IsEnabledBindRefNo = true;
            IsEnabledCleanBindRefNo = false;
        }

        private void SetCompControlVisibility() {
            UcAgentVM.IsShowAgentRemark = false;
            UcAgentIntroducerVM.IsShowAgentRemark = false;
            if (__origPageActionType == ActionType.CONTINUE) {
                IsEnableCbPlayType = UcCustomerVM.wIsEnabled = IsEnableTbGunterID = UcAgentIntroducerVM.wIsEnabled =
                    IsEnableNewSite = IsEnableNumTax = IsEnableCbCommType = IsEnableTbCommDay = IsEnableTbAgentCommPent = IsEnableNumDrag = false;
                //Rollsmary營運管理 Phase2 (OP#4531)  2. 每場有可以轉變佔成比例
                //IsEnableBtnAddOpeTranComp = IsEnableLbOpeTranComp = false;
            }
        }

        private void RecEdiitibility(bool allow, bool pIsAdiminMode = false) {
            IsEnableCbPlayType = IsEnableLbOpeTranComp = UcCustomerVM.wIsEnabled = UcGameSiteVM.wIsEnabled = UcAgentVM.wIsEnabled =
            IsEnableTbGunterID = IsEnableTbGunterLogin = IsEnableTbGunterPassword = UcAgentIntroducerVM.wIsEnabled =
            IsEnableNewSite = IsEnableNumTax = IsEnableCbCommType = IsEnableTbCommDay = IsEnableCbCapitalCurrCode = IsEnableCbSettleCurrCode =
            IsEnableCbCusCurrCode = IsEnableCapFxRateProd = IsEnableCapFxRateDivide =
            IsEnableCapToCompFxRateProd = IsEnableCapToCompFxRateDivide = IsEnableNumCustFxRateProd = IsEnableNumCustFxRateDivide =
            IsEnableNumCustToCompFxRateProd = IsEnableNumCustToCompFxRateDivide = IsEnableNumAmount = IsEnableTbAgentCommPent =
            IsEnableNumDrag = IsEnableBtnAddOpeTranComp = IsEnableNumRolling = IsEnableNumWinlose = IsEnableCbSite =
            IsEnableChkIsMainIntroduce = IsEnableIsAllowSubmitRatio = allow;

            if (allow && pIsAdiminMode == true) {
                IsEnableChkIsBPlayCutOff = allow;
            }

            if (allow && ParamIn.bData is int) {
                int _wSeqNo = Convert.ToInt32(ParamIn.bData);
                if (_wSeqNo != 1 && pIsAdiminMode == false) {
                    UcAgentIntroducerVM.wIsEnabled = false;
                    IsEnableNumDrag = IsEnableCbCommType = IsEnableTbCommDay = IsEnableTbAgentCommPent = false;
                    //Rollsmary營運管理 Phase2 (OP#4531) 2. 每場有可以轉變佔成比例
                    //IsEnableBtnAddOpeTranComp = false;
                }
            }

            //如果有加彩過，本金就不可以修改
            if (allow && (OperateTranDtl.wSeqNo > 1 || (OperateTranDtl.wSeqNo == 1 && OperateTranDtl.wStatusOperate != "1" && OperateTranDtl.wCapitalTempSMSStr != null && OperateTranDtl.wCapitalTempSMSStr.Contains("+")))) {
                IsEnableNumAmountCapital = false;
            }

            //第一場第一局之後本金就不可以修改，如果第一場第一局有加彩過，即使是要求修改后變為設定中也不可以修改本金
            if (OperateTranDtl.wSeqNo > 1 || (OperateTranDtl.wSeqNo == 1 && OperateTranDtl.wStatusOperate != "1")) {
                IsEnableNumAmountCapital = false;
            }

            //第一場第一局的設定中可以修改拖數，之後都不可以修改了，包括Admin mode  2017-03-08
            if ((!(OperateTranDtl.wSeqNo == 1 && OperateTranDtl.wLastSectionNo == 1 && OperateTranDtl.wStatusOperate == "1")) && IsEnableNumDrag) {
                IsEnableNumDrag = false;
            }

            if (__origPageActionType == ActionType.CONTINUE || (OperateTranDtl.wSeqNo > 1 && OperateTranDtl.wLastSectionNo == 1 && OperateTranDtl.wStatusOperate == "1")) {//續場的時候場地要可以修改, 2019-09-03,R#61966,OP#27926,營運新增及修改問題,續場的時候設定中要可以修改場地
                UcGameSiteVM.wIsEnabled = true;
            }
        }

        private void CheckStatus(string pStatusPlace, string pStatusOpearte, long pOpearteTranRID) {
            // Operate Status 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場,7 要求修改佔成, 9 已取消, 10 已離場
            string _orgStatusOperate = pStatusOpearte;
            if (pStatusOpearte == "1") {//設定中
                StatusOpearteSource = OperateTranDtl.wIsOpened == true ? Share.Global.OptionLst.OperateStatusLst.Options_NotconFrmOpn : Share.Global.OptionLst.OperateStatusLst.Options_Notconfirm;
                //修改為, 只有在未開場時或續場設定中才可以修改點成及拖數 2017-1-11 
                ReSetSettingStatus(pStatusOpearte);

                //那如果有加彩過，本金就不可以修改,因為設定中有可能是要求修改確認之後跳過來的
                if (OperateTranDtl.wCapitalTempSMSStr != null && OperateTranDtl.wCapitalTempSMSStr.Contains("+")) {
                    IsEnableNumAmountCapital = false;
                } else if (OperateTranDtl.wSeqNo == 1 && OperateTranDtl.wSectionNo == 1) {//第一場第一局沒有修改過佔成，本金可以修改
                    IsEnableNumAmountCapital = true;
                } else if (OperateTranDtl.wSeqNo > 1 && OperateTranDtl.wSectionNo == 1) {//續場的時候狀態只要是設定中並且沒加過彩就可以加本金
                    VisAddSpecialCapital = Visibility.Visible;
                }
            } else if (pStatusOpearte == "2") {//要求開場 //
                RecEdiitibility(false);
                if (pStatusPlace != "2") {
                    StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options_Notconfirm;
                } else {
                    StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options_NotApprove;
                }
            } else if (pStatusOpearte == "3" && pStatusPlace == "2") {
                StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options_NotApprove;
                RecEdiitibility(true);
            } else if (pStatusOpearte == "3" || pStatusOpearte == "4" || pStatusOpearte == "5" || pStatusOpearte == "6") {
                StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options_NotApprove;
                RecEdiitibility(false);
            }
            // else if (pStatusOpearte == "7" && pStatusPlace == "2") { //要求修改佔成，並且已經確認
            else if (pStatusOpearte == "7") { //要求修改佔成，並且已經確認
                RecEdiitibility(false);
                StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options_NotApprove;
                //if (pStatusPlace == "2") { 要求修改佔成的按鈕不需要確認
                IsEnabledbtnSectionRatio = true;
                //}
            } else if (pStatusOpearte == "9") {//9 Add 已取消
                StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options;
                IsEnableCbStatusOpearate = false;
                RecEdiitibility(false);
            } else if (pStatusOpearte == "10") {//已離場
                StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options;
                IsEnableCbStatusOpearate = false;
                RecEdiitibility(false);
                IsEnableGameSettle = true;
            } else {
                StatusOpearteSource = Share.Global.OptionLst.OperateStatusLst.Options;
                IsEnableCbStatusOpearate = false;
                RecEdiitibility(false);
            }

            // if (Convert.ToInt32(pStatusOpearte) > 5 && Convert.ToInt32(pStatusOpearte) != 7) {//7:要求修改佔成
            //  加上要求修改佔成, 第二局（開始就有臨時結算了. 2017-1-9 ), 
            if ((Convert.ToInt32(pStatusOpearte) > 5 && Convert.ToInt32(pStatusOpearte) != 7) || OperateTranDtl.wLastSectionNo > 1) {
                VisSettleBorder = Visibility.Visible;
                VisTotalSettleBorder = Visibility.Visible;
                if ((OperateTranDtl.wCurSectionRolling != 0 || OperateTranDtl.wCurSectionWinLoss != 0) && pStatusOpearte != "7") {//要求修改佔成的時候不能看到本局的轉碼數和上下數
                    VisSectionSettleBorder = Visibility.Visible;
                } else {
                    VisSectionSettleBorder = Visibility.Collapsed;//修成佔成之後會重新load
                }
                TxtOperateSettleInfo = Lang.txtOperateSettleInfo + "(" + OperateTranDtl.wSettleCurrCode + ")";
                //LoadOperateTranSettleByOperateTranRID(pOpearteTranRID);
                LoadOperateTranSettleDtlByOperateTranRID(pOpearteTranRID);
            } else {
                VisSettleBorder = Visibility.Collapsed;
                VisTotalSettleBorder = Visibility.Collapsed;
                VisSectionSettleBorder = Visibility.Collapsed;
            }
            OperateTranDtl.wStatusOperate = _orgStatusOperate;
            //當前場已經結束的局某些不可修改
            if (OperateTranDtl.wSectionNo != OperateTranDtl.wLastSectionNo) {
                IsEnableCbStatusOpearate = false;
                IsEnableOpenAmountStr = false;//已經結束的局不可修改開工金額
            }

            if (OperateTranDtl.wSeqNo == 1) {//第二場開始才可以修改開工金額
                IsEnableOpenAmountStr = false;
            }
        }


        private void ReSetSettingStatus(string pStatusOpearte) {
            //修改為, 只有在未開場時或續場設定中才可以修改點成及拖數 2017-1-11 
            //開場后wOpenBalance 不為NULL
            if (pStatusOpearte == "1") {
                if (OperateTranDtl.wOpenBalance != null) {
                    IsEnableLbOpeTranComp = IsEnableBtnAddOpeTranComp = false;
                    IsEnableNumDrag = false;
                }
            }

        }

        private void OperateTranDtl_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wPlayType":
                    if (OperateTranDtl.wPlayType != null) {
                        if (OperateTranDtl.wPlayType == "LIVE") {
                            foreach (var item in OperateTranCompLst) {
                                //營運公司佣金率默認 From  RollsMary.dbo.mSysTable  WHERE wItemCode = 'OPERATE_COMPCOMMRATE'
                                item.wCommRate = LoginInfo.wOperateCompCommRate;
                            }
                        } else if (OperateTranDtl.wPlayType == "TEL") {
                            foreach (var item in OperateTranCompLst) {
                                if (item.wIsMainComp == 'Y') {
                                    item.wCommRate = 2.2M;
                                } else {
                                    //營運公司佣金率默認 From  RollsMary.dbo.mSysTable  WHERE wItemCode = 'OPERATE_COMPCOMMRATE'
                                    item.wCommRate = LoginInfo.wOperateCompCommRate;
                                }
                            }
                        }
                    }
                    break;

                case "wSettleCurrCode":
                    if (CurrCodeLst.Options.Count > 0 && CurrCodeLst.Options.Select(s => s.Key).FirstOrDefault() == "CNY") {
                        OperateTranDtl.wCustCurrCode = "CNY";
                    }
                    break;
                case "wCommType":
                case "wGameSite":
                    SetOperateDtlCommRate();
                    OperateTranDtl.wLocationGrpRid = UcGameSiteVM.GameSiteData.wLocationGrpRidField;//GameSiteLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).Select(s => s.wLocationGrpRidField).FirstOrDefault();
                    //轉移至SetOperateDtlCommRate()
                    //if (LookUpByTypeLst != null && LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && s.wType == "COMMTYPERATE") != null) {
                    //    bool _wHaveStaffField = GameSiteLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).Select(s => s.wHaveStaffField).FirstOrDefault() == 1 ? true : false;

                    //    if (LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE" || s.wType == "COMMTYPERATE_D")).Select(p => p.wTitle).Count() <= 1 || _wHaveStaffField) {
                    //        OperateTranDtl.wCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE")).Select(p => p.wTitle).FirstOrDefault());
                    //    } else {
                    //        OperateTranDtl.wCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE_D")).Select(p => p.wTitle).FirstOrDefault());
                    //    }

                    //} else {
                    //    OperateTranDtl.wCommRate = 0;
                    //}

                    break;
                case "wCurSectionCapital":
                    //if (IsEnableNumOnTableCapitalAmt) {
                    //    OperateTranDtl.wOnTableCapitalAmt = OperateTranDtl.wCurSectionCapital;
                    //}
                    OperateTranDtl.wOnTableCapitalAmt = OperateTranDtl.wCurSectionCapital;
                    //CalcwAmount();
                    break;
                case "wStatusOperate":
                    VisCapitalTemp = Visibility.Collapsed;//只有狀態為加彩的時候顯示
                    VisSectionSettleBorder = Visibility.Collapsed;//只有要求離場時才可以修改.
                    IsEnabledbtnSectionRatio = false;
                    if (OperateTranDtl.wStatusOperate != null) {
                        if (__oldOperateStatus != OperateTranDtl.wStatusOperate && OperateTranDtl.wStatusOperate == "2") {// 要求開場

                        }
                        // else if (__oldOperateStatus != OperateTranDtl.wStatusOperate && OperateTranDtl.wStatusOperate == "5") {  
                        else if (OperateTranDtl.wStatusOperate == "5") { //改為只要是要求加彩都顯示示加彩金額
                            VisCapitalTemp = Visibility.Visible;
                        }
                        // else if (__oldOperateStatus != OperateTranDtl.wStatusOperate && OperateTranDtl.wStatusOperate == "6") {
                        else if (OperateTranDtl.wStatusOperate == "6") {//只有要求離場才可以修改
                            VisSectionSettleBorder = Visibility.Visible;
                            TxtOperateSettleInfo = Lang.txtOperateSettleInfo + "(" + OperateTranDtl.wSettleCurrCode + ")";
                            IsEnableNumWinlose = IsEnableNumRolling = true;
                        } else if (OperateTranDtl.wStatusOperate == "7") {
                            IsEnabledbtnSectionRatio = true;
                        }

                        if (OperateTranDtl.wStatusOperate != "5" && __isModifyOpenAmountStr == false) {//如果切換狀態，並且不為要求加彩的話，要變回開始的開工金額
                            OperateTranDtl.wOpenAmountStr = __orgOpenAmountStr;
                        }
                    }
                    break;
                case "wCapitalFxRate":
                case "wCapitalFxRateDiv":
                case "wCustFxRate":
                case "wCustFxRateDiv":
                    CalcwAmount();
                    break;
                case "wCurSectionRollingWithNull":
                    OperateTranDtl.wCurSectionRolling = OperateTranDtl.wCurSectionRollingWithNull ?? 0;
                    break;
                case "wOnTableCapitalAmt":
                    //第一局改本場出碼本金的時候，本局的出碼本金也要跟著改
                    if (OperateTranDtl.wLastSectionNo == 1) {
                        OperateTranDtl.wCurSectionOnTableCapitalAmt = OperateTranDtl.wOnTableCapitalAmt;
                    }
                    break;
                case "wCapitalTemp":
                    if (OperateTranDtl.wSeqNo > 1) {//第二場之後才有開工金額
                        if (__isModifyOpenAmountStr == false && !(__preStatusOperate == "5" && __orgStatusPlace == "1")) {//如果沒有修改開工金額, 並且最開始的狀態不為未確認的要求加彩
                            OperateTranDtl.wOpenAmountStr = __orgOpenAmountStr + ((OperateTranDtl.wCapitalTemp ?? 0) > 0 ? (" + " + Func.GetValueByBase(OperateTranDtl.wCapitalTemp).ToString(ConstantString.STR_AMT_FORMAT)) : string.Empty);
                        }
                    }
                    break;
                case "wOpenAmountStr":
                    if (OperateTranDtl.wOpenAmountStr != (__orgOpenAmountStr + ((OperateTranDtl.wCapitalTemp ?? 0) > 0 ? (" + " + Func.GetValueByBase(OperateTranDtl.wCapitalTemp).ToString(ConstantString.STR_AMT_FORMAT)) : string.Empty))) {
                        __isModifyOpenAmountStr = true;
                    }
                    break;
                case "wCustCurrCode":
                    OnCleanBindOperateRefNoCommand();
                    break;
            }
        }

        private bool CheckOperateSettleCutOff(string pGameSite) {
            var rt = new CheckOperateSettleCutOffRt() { pGameSite = pGameSite };
            var rp = __repositoryDb.CheckOperateSettleCutOff(rt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                return false;
            } else {
                return rp.wReturn;
            }
        }

        private void _UcPhotoVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (UcOpPhotoVM.wPhoto != null && UcOpPhotoVM.wFileName != null) {
                //_photoRt.wDocExt = UcPhotoVM.wFileExt;
                //_photoRt.wDocName = UcPhotoVM.wFileName;
                //上傳新圖片之後更改wRefRID,用此來標識照片是否修改過
                //_photoRt.wRefRID = DateTime.Now.Ticks;
                UcOpPhotoVM.isVisReadOnly = Visibility.Collapsed;
                _isPhotoEdit = true;

            }
        }


        private void CalcwAmount() {
            OperateTranDtl.wAmount = ((TxtCurSectionOrgCapital ?? 0) + (TxtAddSpecialCapital ?? 0)) *//R#35269 續場加本金的時候同時需要改變結算金額
                (OperateTranDtl.wCapitalFxRate == 0 ? 1 : OperateTranDtl.wCapitalFxRate) *
                (OperateTranDtl.wCustFxRate == 0 ? 1 : OperateTranDtl.wCustFxRate) /
                ((OperateTranDtl.wCapitalFxRateDiv ?? 0) == 0 ? 1 : OperateTranDtl.wCapitalFxRateDiv ?? 1) /
                ((OperateTranDtl.wCustFxRateDiv ?? 0) == 0 ? 1 : OperateTranDtl.wCustFxRateDiv ?? 1);

            __tmpAmountF = TxtCurSectionOrgCapital ?? 0;
            __tmpCapitalFixRate = OperateTranDtl.wCapitalFxRate;
            __tmpCustFixRate = OperateTranDtl.wCustFxRate;
            if (OperateTranDtl.wCustToCompFxRate == 1) {
                OperateTranDtl.wCustToCompFxRate = OperateTranDtl.wCustFxRate;
            }
            if (OperateTranDtl.wCustToCompFxRateDiv == 1) {
                OperateTranDtl.wCustToCompFxRateDiv = OperateTranDtl.wCustFxRateDiv;
            }
            if (OperateTranDtl.wCapitalToCompFxRate == 1) {
                OperateTranDtl.wCapitalToCompFxRate = OperateTranDtl.wCapitalFxRate;
            }
            if (OperateTranDtl.wCapitalToCompFxRateDiv == 1) {
                OperateTranDtl.wCapitalToCompFxRateDiv = OperateTranDtl.wCapitalFxRateDiv;
            }
        }

        private void AdminModeAction() {
            RecEdiitibility(true, true);
            OperateTranDtl.wIsAdminMode = "Y";
            ShowMessage(DialogType.Information, "ADMIN MODE");
            TxtAdminPwd = string.Empty;
            IsEnableGameSettle = true;
        }

        private async void Print(List<long> wRowID) {
            await BaseSPIOUPrint(wRowID);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.PrintCommand, true);

        }

        private void OnFollowStaffCommand(object param) {

            // OP#2323營運管理Dtl界面的TextBox改為手動輸入跟單員工
            Messenger.Default.Register<PopupReturnMessage>(this, "FOLLOWSTAFF", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "FOLLOWSTAFF");
                if (m.pResult == PopupResultType.Success || m.pResult == PopupResultType.Cancel) {
                    if (m.pResultModel != null) {
                        if (m.pResultModel is ShiftUserModel && m.pResultModel != null) {
                            __getShiftUserModel = m.pResultModel as ShiftUserModel;
                            if (__getShiftUserModel.ShiftUserData != null) {
                                TxtFollowerCName = Lang.wFollowStaff + ": " + __getShiftUserModel.ShiftUserData.wCNameField;
                            }

                        }
                    }
                }
            });

            OperateTranDtl.wHavePlaceStaff = string.IsNullOrEmpty(OperateTranDtl.wGameSite) ? 0 : UcGameSiteVM.GameSiteData.wHaveStaffField;//GameSiteLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).Select(s => s.wHaveStaffField).FirstOrDefault();

            CreatePopup(typeof(FollowStaffView), "FOLLOWSTAFF", new ModelBase() { bData = ((RollsMary.Operate.ViewModel.OperateTranDtlViewModel)param).OperateTranDtl }, true, ActionType.INSERT);
        }


        private void OnFaceProcessCommand(object param) {
            Messenger.Default.Register<PopupReturnMessage>(this, "FACEPROCESS", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "FACEPROCESS");
                if (m.pResult == PopupResultType.Success) {
                    if (m.pResultModel != null) {
                        if (m.pResultModel is PopuOpIdentifyFaceCustModel && m.pResultModel != null) {
                            if ((PopuOpIdentifyFaceCustModel)m.pResultModel != null) {
                                OperateTranDtl.wCustCName = ((PopuOpIdentifyFaceCustModel)m.pResultModel).wCustCName;
                            }

                        } else if (m.pResultModel is OperateFaceProcessModel && m.pResultModel != null) {
                            if ((OperateFaceProcessModel)m.pResultModel != null) {
                                __opFaceLst = ((OperateFaceProcessModel)m.pResultModel).opFaceLst;
                                __customerMappingByCustRIDLst = ((OperateFaceProcessModel)m.pResultModel).customerMappingLst;
                            }
                        }

                    }
                    LoadOpCustPhotoDtl();
                }
            });
            OperateTranDtl.wCustomerRID = UcCustomerVM.wCustomerRID;
            CreatePopup(typeof(PopupOperateFaceProcessView), "FACEPROCESS", new ModelBase() { bData = ((RollsMary.Operate.ViewModel.OperateTranDtlViewModel)param).OperateTranDtl }, true, ActionType.INSERT);
        }

        private void OnSectionRatioCommand(object param) {
            Messenger.Default.Register<PopupReturnMessage>(this, "SectionRatio", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "SectionRatio");
                if (m.pResult == PopupResultType.Success || m.pResult == PopupResultType.Cancel) {
                    if (m.pResult == PopupResultType.Success) {
                        //重新load
                        LoadData(false);
                        IsEnabledbtnSectionRatio = false;

                    }

                }
            });

            OperateTranDtl.wHavePlaceStaff = string.IsNullOrEmpty(OperateTranDtl.wGameSite) ? 0 : UcGameSiteVM.GameSiteData.wHaveStaffField;//GameSiteLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).Select(s => s.wHaveStaffField).FirstOrDefault();

            PopupOperateSectionRatioModel _modle = new PopupOperateSectionRatioModel() { pGetOperateTranDtlLst = ((RollsMary.Operate.ViewModel.OperateTranDtlViewModel)param).OperateTranDtl, pOperateTranCompLst = OperateTranCompLst.ToList() };
            if (OperateTranDtl != null && OperateTranDtl.wHavePlaceStaff == 1 && OperateTranDtl.wIsMainIntroduce == 'Y') {
                _modle.pIsHavePlaceStaff = true;
                __isHavePlaceStaff = true;
            } else {
                _modle.pIsHavePlaceStaff = false;
                __isHavePlaceStaff = false;
            }
            _modle.pHaveStaff = OperateTranDtl.wHavePlaceStaff;
            CreatePopup(typeof(PopupOperateSectionRatioView), "SectionRatio", new ModelBase() { bData = _modle }, true, ActionType.INSERT);
        }

        private void RegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<Base.Model.OpSelectCustMessage>(this, OnOpSelectCustMessage);
        }

        private void OnOpSelectCustMessage(Base.Model.OpSelectCustMessage pSelectCust) {
            UcCustomerVM.wCustomerRID = pSelectCust.wCustomerRID;
        }

        private void SetOperateDtlCommRate() {
            if (__isFirstLoad == false) {//R#36623 手動變化場地的時候才需要邊佣金率
                if (LookUpByTypeLst != null && LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && s.wType == "COMMTYPERATE") != null) {
                    bool _wHaveStaffField = UcGameSiteVM.GameSiteData.wHaveStaffField == 1 ? true : false;//GameSiteLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).Select(s => s.wHaveStaffField).FirstOrDefault() == 1 ? true : false;

                    if (LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE" || s.wType == "COMMTYPERATE_D")).Select(p => p.wTitle).Count() <= 1 || _wHaveStaffField) {
                        OperateTranDtl.wCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE")).Select(p => p.wTitle).FirstOrDefault());
                    } else {
                        OperateTranDtl.wCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE_D")).Select(p => p.wTitle).FirstOrDefault());
                    }
                    SetVisCommDay();
                    SetCompanyRate();

                } else {
                    OperateTranDtl.wCommRate = 0;
                }
            }
            SetComm();//2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改,這裡的代理佣金只是顯示用，不參與計算
        }

        private void SetVisCommDay() {
            if (OperateTranDtl != null && OperateTranDtl.wCommType == "6") {
                VisCommDay = Visibility.Visible;
            } else {

                VisCommDay = Visibility.Collapsed;
            }
        }

        private void SetComm() {
            if (CommOptLst != null && CommOptLst.Count() > 0) {
                //if (string.IsNullOrEmpty(TxtComm)) {
                //    TxtComm = Lang.wAgentComm + ":" + CommOptLst.Where(s => s.Key == OperateTranDtl.wCommType).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
                //}
                if (string.IsNullOrEmpty(OperateTranDtl.wBPlayCommStr)) {
                    OperateTranDtl.wBPlayCommStr = CommOptLst.Where(s => s.Key == OperateTranDtl.wCommType).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
                }
                if (OperateTranDtl != null && OperateTranDtl.wCommType == "7") {
                    VisComm = Visibility.Visible;
                } else {
                    VisComm = Visibility.Collapsed;
                }
            }
        }

        //新增公司佣金率 即結:  佣金率 2.4 月結  自己館:  1.9 其他館:1.8
        private decimal GetNewCompanyRate() {
            //營運公司佣金率默認 From  RollsMary.dbo.mSysTable  WHERE wItemCode = 'OPERATE_COMPCOMMRATE'
            decimal _compCommRate = LoginInfo.wOperateCompCommRate;
            if (LookUpByTypeLst != null && LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && s.wType == "COMMTYPERATE") != null) {
                bool _wHaveStaffField = UcGameSiteVM.GameSiteData.wHaveStaffField == 1 ? true : false;// GameSiteLst.Where(r => r.wCodeField == OperateTranDtl.wGameSite).Select(s => s.wHaveStaffField).FirstOrDefault() == 1 ? true : false;

                if (LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE" || s.wType == "COMMTYPERATE_D")).Select(p => p.wTitle).Count() <= 1 || _wHaveStaffField) {
                    _compCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE")).Select(p => p.wTitle).FirstOrDefault());
                } else {
                    _compCommRate = Convert.ToDecimal(LookUpByTypeLst.Where(s => s.wCode == OperateTranDtl.wCommType && (s.wType == "COMMTYPERATE_D")).Select(p => p.wTitle).FirstOrDefault());
                }
            }
            return _compCommRate;
        }

        private void SetCompanyRate() {
            //R#32670  [營運]還款天期和佣金率設定 佔成的佣金率不用跟著代理佣金率變
            //if (OperateTranDtl.wCommType == "1" || OperateTranDtl.wCommType == "3") {
            //    if (OperateTranCompLst != null && OperateTranCompLst.Count() > 0) {
            //        OperateTranCompLst.ToList().ForEach(s => s.wCommRate = OperateTranDtl.wCommRate);
            //    }
            //} else {
            //營運公司佣金率默認 From  RollsMary.dbo.mSysTable  WHERE wItemCode = 'OPERATE_COMPCOMMRATE'
            decimal _compCommRate = LoginInfo.wOperateCompCommRate;

            foreach (var _data in OperateTranCompLst) {
                //OP#36187, B數時 佔成佣金率都預設是2.75
                if (OperateTranDtl.wCommType == "7") {
                    _compCommRate = 2.75M;
                }
                if (OperateTranDtl.wPlayType != null) {
                    if (OperateTranDtl.wPlayType == "TEL" && _data.wIsMainComp == 'Y') {
                        _compCommRate = 2.2M;
                    }
                }
                _data.wCommRate = _compCommRate;
            }

            // }
        }

        private bool CheckOpSectionTemp() {
            bool _rtn = false;
            GetOperateTranSectionTempForCheckRt _rt = new GetOperateTranSectionTempForCheckRt() {
                pOperateTranDtlRID = OperateTranDtl.RowID,
                pLastSectionNo = OperateTranDtl.wLastSectionNo,
                pStatusPlace = "1"
            };
            GetOperateTranSectionTempForCheckRp _rp = __repositoryDb.GetOperateTranSectionTempForCheck(_rt);
            if (_rp.wRecordCount > 0) {
                _rtn = true;
            }
            return _rtn;
        }

        private void OpenPopupSMSResend() {
            try {
                CreatePopup(typeof(PopupOperateDtlSMSResendView).Module.Name, typeof(PopupOperateDtlSMSResendView).FullName, "POPUPOPDTLSMSRESEND", new ModelBase() { bData = OperateTranDtl, bFunctionCd = "POPUPOPDTLSMSRESEND" }, true, ActionType.EDIT);
            } catch (Exception) {
            }
        }

        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                case "OPCUSTPHOTO":
                    IsShowOpCustPhotoStatus = !IsShowOpCustPhotoStatus;
                    break;
            }
        }

        private async void LoadOpCustPhotoDtl() {
            if (OperateCustPhotoDtlLst != null) {
                OperateCustPhotoDtlLst.Clear();
            }
            //Task #37423 營運客人相片處理 營運單客人照片位置想顯示埋所選擇客人名稱對應照片
            //OperateDbService.GetDocumentByCategoryTypeRp _docRp = await __repositoryDb.GetDocumentByCategoryType(
            //            new OperateDbService.GetDocumentByCategoryTypeRt() {
            //                pRefRID = ParamInOperateTranDtl.wOperateTranRID,
            //                pCategory = "OPERATETRAND_FACE",
            //                pType = FileType.PHOTO.ToString(),
            //                bPageNum = 1,
            //                bPageSize = 9999
            //            });
            long? _customerRID = UcCustomerVM.wCustomerRID;
            OperateDbService.GetOperateCustPhotoByDocumentRp _docRp = await __repositoryDb.GetOperateCustPhotoByDocument(
                        new OperateDbService.GetOperateCustPhotoByDocumentRt() {
                            pOpTranRID = ParamInOperateTranDtl.wOperateTranRID,
                            pCustomerRID = _customerRID,
                            bPageNum = 1,
                            bPageSize = 9999
                        });
            if (_docRp != null && _docRp.wLst != null && _docRp.wLst.Count() > 0) {
                OperateCustPhotoDtlLst = new ObservableCollection<Model.OpDocumentModel>();
                _docRp.wLst.ToList().ForEach(s => OperateCustPhotoDtlLst.Add(new Model.OpDocumentModel() {
                    wCageCodeIn = s.wCageCodeIn,
                    wCategory = s.wCategory,
                    wCompNo = s.wCompNo,
                    wDesc = s.wDesc,
                    wDocExt = s.wDocExt,
                    wDocName = s.wDocName,
                    wFileDataByte = s.wFileDataByte,
                    wFileData = s.wFileData,
                    wFileDataStreamID = s.wFileDataStreamID,
                    wRefRID = s.wRefRID,
                    ExtensionData = s.ExtensionData,
                    wRefTable = s.wRefTable,
                    wType = s.wType,
                    wStatus = s.wStatus,
                    RowID = s.RowID
                }));
                foreach (var item in OperateCustPhotoDtlLst) {
                    if (item.wFileDataByte != null) {
                        item.UcPhotoViewModel.RowID = item.RowID;
                        item.UcPhotoViewModel.wRefTable = item.wRefTable;
                        item.UcPhotoViewModel.wCategory = item.wCategory;
                        item.UcPhotoViewModel.docResult = item;
                        item.UcPhotoViewModel.wFaceGroupGuid = OperateTranDtl.wFaceGroupGuid;
                        item.UcPhotoViewModel.IsFaceProcess = true;
                        item.UcPhotoViewModel.PropertyChanged += UcPhotoViewModel_PropertyChanged;
                        SetUcPhotoViewModel(item.UcPhotoViewModel, item.wFileDataByte, null, true);
                    }
                }

                VisOpCustPhotoLbx = Visibility.Visible;
            } else {
                VisOpCustPhotoLbx = Visibility.Collapsed;
            }

        }

        private void UcPhotoViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "RowID":
                    if (sender is UcPhotoViewModel) {
                        UcPhotoViewModel _UVPhoto = (UcPhotoViewModel)sender;
                        if (_UVPhoto != null && _UVPhoto.RowID == 0) {
                            Model.OpDocumentModel _model = OperateCustPhotoDtlLst.Where(r => r.UcPhotoViewModel.RowID == 0).FirstOrDefault();
                            if (_model != null) {
                                OperateCustPhotoDtlLst.Remove(_model);
                            }

                        }

                    }
                    break;
                default:
                    break;
            }
        }

        private UcOpPhotoViewModel SetUcPhotoViewModel(UcOpPhotoViewModel _uVModel, byte[] _ImageArray, string _fileName, bool _isShowDelCommand) {
            var bi = new BitmapImage();
            if (!string.IsNullOrEmpty(_fileName)) {
                _uVModel.wFileName = Path.GetFileNameWithoutExtension(_fileName);
                _uVModel.wFileExt = Path.GetExtension(_fileName);
                _uVModel.wFileExt = _uVModel.wFileExt.Trim('.');
            }
            //var _url = new Uri(_fileName, UriKind.Absolute);
            _uVModel.IsShowAddCommand = false;
            _uVModel.IsShowDelCommand = _isShowDelCommand;
            _uVModel.isVisReadOnly = System.Windows.Visibility.Collapsed;
            _uVModel.ucPhotoWidth = "100";
            _uVModel.ucPhotoHeight = "100";
            _uVModel.borderThickness = 0;
            _uVModel.NewPhoto = true;
            _uVModel.IsAutoSave = false;
            _uVModel.wBytePhoto = _ImageArray;

            //DetectFace Result取得
            var _image = new BitmapImage();
            using (var _ms = new MemoryStream(_ImageArray)) {
                _image.BeginInit();
                _image.CacheOption = BitmapCacheOption.OnLoad; // here
                _image.StreamSource = _ms;
                _image.EndInit();
            }
            _uVModel.wPhoto = _image;

            return _uVModel;
        }

        private void _UcCustomerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCustomerRID": //fix相同名字的客人不能觸發PropertyChanged的問題 20171229
                case "wCustCName":
                    LoadOpCustPhotoDtl();
                    GetCustomerResult _selectedData = new GetCustomerResult();
                    if (UcCustomerVM.wCustomerRID > 0 && UcCustomerVM.CustomerDataFullLst != null) {
                        _selectedData = UcCustomerVM.CustomerDataFullLst.Where(r => r.RowID == UcCustomerVM.wCustomerRID).FirstOrDefault();
                    }
                    if (_selectedData != null && _selectedData.wIsBlackList == 'Y') {
                        VischkBlackList = Visibility.Visible;
                        if (OperateTranDtl.RowID <= 0) {
                            ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoCustBlackList, _selectedData.wCustCName, _selectedData.wBlackListRemark));
                        }

                    } else {
                        VischkBlackList = Visibility.Collapsed;
                        //轉移到UcOpCustomerViewModel.GetCustomerMappingLst裡面
                        //if (OperateTranDtl.RowID <= 0 && UcCustomerVM.wCustomerRID > 0 && UcCustomerVM.BlackCustomerMappingData != null && UcCustomerVM.BlackCustomerMappingData.RowID > 0) {
                        //    string _agentInfo = string.Empty;
                        //    string _custInfo = string.Empty;
                        //    if (UcCustomerVM.BlackCustomerMappingData.wIsBlackList == 'Y') {
                        //        _agentInfo = UcCustomerVM.BlackCustomerMappingData.wAgentCode_Display + " " + UcCustomerVM.BlackCustomerMappingData.wAgentCName;
                        //        _custInfo = UcCustomerVM.BlackCustomerMappingData.wCustCName;
                        //    } else if (UcCustomerVM.BlackCustomerMappingData.wMappingIsBlackList == 'Y') {
                        //        _agentInfo = UcCustomerVM.BlackCustomerMappingData.wMappingAgentCode_Display + " " + UcCustomerVM.BlackCustomerMappingData.wMappingAgentCName;
                        //        _custInfo = UcCustomerVM.BlackCustomerMappingData.wMappingCustCName;
                        //    }
                        //    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoSimilarCustBlackList, _agentInfo, _custInfo));
                        //}


                    }
                    //OnCleanBindOperateRefNoCommand();
                    break;
                default:
                    break;
            }
        }
        #endregion
    }

    //public enum OperateStatusType {
    //    NEW_SINGLE,         // 新單
    //    NEW_All,            // 新單
    //    EDIT,               // 修改
    //    CANCEL,             // 取消        
    //    EXIT,               // 離場
    //    SETTLE,             // 結算

    //    CONTINUE_NEW,       // 續場修改
    //    CONTINUE_EDIT,       // 續場修改

    //    ADMINMODE
    //}

    //public sealed class IsEnabledConverter : System.Windows.Data.IValueConverter {

    //    public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {

    //        #region New List - Single 新單

    //        string[] _New_List = new string[]{
    //            "wSPIOURefNo"
    //            ,"wGunterID"
    //            ,"wPlayType"
    //            ,"wGunterLogin"
    //            ,"wGunterPassword"
    //            ,"wAgentCodeIn"
    //            ,"wExternalAgentCodeName"
    //            ,"wTableName"
    //            ,"wCustCName"
    //            //,"wGameSite"
    //            ,"wCapitalType"
    //            ,"wCapital"
    //            ,"wOnTableCapitalAmt"
    //            ,"wOpenBalanceRemark"
    //            ,"wGameSiteTax"

    //            //第二貨幣
    //            ,"btnShowCapitalFxRate"

    //            //本金貨幣
    //            ,"wCapitalCurrCode"
    //            ,"wCapitalFxRate"
    //            ,"wCapitalFxRateDiv"
    //            ,"wCapitalToCompFxRate"
    //            ,"wCapitalToCompFxRateDiv"

    //            //客人貨幣
    //            ,"wCustFxRate"
    //            ,"wCustFxRateDiv"
    //            ,"wCustToCompFxRate"
    //            ,"wCustToCompFxRateDiv"
    //            ,"wCustCurrCode"

    //            //結算貨幣
    //            ,"wSettleCurrCode"
    //            ,"wAmount"


    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            ,"wStatusOperate"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"
    //            //,"wCurrentCapital"


    //            //佔成
    //            ,"wRatio"
    //            //,"wCommRate"
    //            ,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            ,"wCommType"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            ,"BtnRatio_Add"
    //            ,"wIsMainIntroduce"
    //            ,"wIsAllowSubmitRatio"

    //            //水錢
    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"

    //            //離枱
    //            //,"wWinLoss"
    //            //,"wRolling"
    //            //,"wPoint"
    //            //,"btnImportRolling"
    //        };

    //        #endregion

    //        #region New List - All customer 新單

    //        string[] _NewAll_List = new string[] {
    //            "wSPIOURefNo"
    //            //,"wGunterID"
    //            ,"wPlayType"
    //            //,"wGunterLogin"
    //            //,"wGunterPassword"
    //            ,"wAgentCodeIn"
    //            //,"wExternalAgentCodeName"
    //            ,"wTableName"
    //            //,"wCustCName"
    //            //,"wGameSite"
    //            //,"wCapitalType"
    //            //,"wCapital"
    //            //,"wOnTableCapitalAmt"
    //            ,"wOpenBalanceRemark"
    //            ,"wGameSiteTax"

    //            //第二貨幣
    //            ,"btnShowCapitalFxRate"

    //            //本金貨幣
    //            ,"wCapitalCurrCode"
    //            ,"wCapitalFxRate"
    //            ,"wCapitalFxRateDiv"
    //            ,"wCapitalToCompFxRate"
    //            ,"wCapitalToCompFxRateDiv"

    //            //客人貨幣
    //            ,"wCustFxRate"
    //            ,"wCustFxRateDiv"
    //            ,"wCustToCompFxRate"
    //            ,"wCustToCompFxRateDiv"
    //            ,"wCustCurrCode"

    //            //結算貨幣
    //            ,"wSettleCurrCode"
    //            ,"wAmount"


    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            //,"wStatusForeign"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"
    //            //,"wCurrentCapital"


    //            //佔成
    //            ,"wRatio"
    //            ,"wCommRate"
    //            ,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            ,"wCommType"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            ,"BtnRatio_Add"
    //            ,"wIsMainIntroduce"
    //            ,"wIsAllowSubmitRatio"

    //            //水錢
    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"

    //            //離枱
    //            //,"wWinLoss"
    //            //,"wRolling"
    //            //,"wPoint"
    //            //,"btnImportRolling"
    //        };

    //        #endregion

    //        #region EDIT List 修改

    //        string[] _Edit_List = new string[]{
    //            //"wForeignTourNo"
    //            //,"wGunterID"
    //            //,"wPlayType"
    //            //,"wGunterLogin"
    //            //,"wGunterPassword"
    //            //,"wAgentCodeIn"
    //            //,"wExternalAgentCodeName"
    //            "wTableName"
    //            //,"wCustCName"
    //            //,"wGameSite"
    //            //,"wCapitalType"
    //            ,"wCapital"
    //            ,"wOnTableCapitalAmt"
    //            ,"wOpenBalanceRemark"

    //            //第二貨幣
    //            ,"btnShowCapitalFxRate"

    //            //本金貨幣
    //            ,"wCapitalCurrCode"
    //            ,"wCapitalFxRate"
    //            ,"wCapitalFxRateDiv"
    //            ,"wCapitalToCompFxRate"
    //            ,"wCapitalToCompFxRateDiv"

    //            //客人貨幣
    //            ,"wCustFxRate"
    //            ,"wCustFxRateDiv"
    //            ,"wCustToCompFxRate"
    //            ,"wCustToCompFxRateDiv"
    //            ,"wCustCurrCode"

    //            //結算貨幣
    //            ,"wSettleCurrCode"
    //            ,"wAmount"

    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            ,"wStatusOperate"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"
    //            //,"wCurrentCapital"


    //            //佔成
    //            ,"wRatio"
    //            ,"wCommRate"
    //            ,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            ,"wCommType"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            ,"BtnRatio_Add"
    //            ,"wIsMainIntroduce"
    //            ,"wIsAllowSubmitRatio"


    //            //水錢
    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"

    //            //離枱
    //            //,"wWinLoss"
    //            //,"wRolling"
    //            //,"wPoint"
    //            //,"btnImportRolling"
    //        };

    //        #endregion

    //        #region Cancel List 取消

    //        string[] _Cancel_List = new string[] { };

    //        #endregion

    //        #region Exit List 離場

    //        string[] _Exit_List = new string[]{
    //            //佔成
    //            "wRatio"
    //            ,"wCommRate"
    //            ,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            ,"wCommType"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            ,"BtnRatio_Add"

    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"

    //            ,"btnSettle"

    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"
    //            //,"wPoint"
    //        };

    //        #endregion

    //        #region Settle List 結算

    //        string[] _Settle_List = new string[] {
    //            //備註
    //            "wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"

    //            //,"wPoint"
    //        };

    //        #endregion

    //        // Continue

    //        #region Continue New List 新單

    //        string[] _CONTINUE_New_List = new string[]{
    //            //"wGunterID"
    //            //,"wPlayType"
    //            //,"wGunterLogin"
    //            //,"wGunterPassword"
    //            //,"wAgentCodeIn"
    //            //,"wExternalAgentCodeName"
    //            "wTableName"
    //            //,"wCustType"
    //            //,"wCustCName"
    //            //,"wGuarantor"
    //            //,"wIsSecretPlay"
    //            //,"wGameSite"
    //            //,"wChipCode"
    //            //,"wForeignType"
    //            //,"wCapitalType"
    //            //,"wMaxIOUHoldAmt"
    //            //,"wIsMaxIOU"
    //            //,"wCapital"
    //            ,"wOnTableCapitalAmt"
    //            //,"wCapLimitAmt"
    //            ,"wOpenBalanceRemark"

    //            //第二貨幣
    //            //,"btnShowCapitalFxRate"

    //            //本金貨幣
    //            //,"wCapitalCurrCode"
    //            //,"wCapitalFxRate"
    //            //,"wCapitalFxRateDiv"

    //            //客人貨幣
    //            //,"wCustCurrCode"
    //            //,"wCustFxRate"
    //            //,"wCustFxRateDiv"

    //            //結算貨幣
    //            //,"wAmount"

    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            ,"wStatusOperate"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"
    //            //,"wCurrentCapital"


    //            //佔成
    //            //,"wRatio"
    //            //,"wCommRate"
    //            //,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            //,"wCreditDay"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            //,"BtnRatio_Add"

    //            //水錢
    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"

    //            //離枱
    //            //,"wWinLoss"
    //            //,"wRolling"
    //            //,"wPoint"
    //            //,"btnImportRolling"
    //        };

    //        #endregion

    //        #region Continue Edit List 續場 - 修改

    //        string[] _CONTINUE_Edit_List = new string[]{
    //            //"wGunterID"
    //            //,"wPlayType"
    //            //,"wGunterLogin"
    //            //,"wGunterPassword"
    //            //,"wAgentCodeIn"
    //            //"wExternalAgentCodeName"
    //            "wTableName"
    //            //,"wCustType"
    //            //,"wCustCName"
    //            //,"wGuarantor"
    //            //,"wIsSecretPlay"
    //            //,"wGameSite"
    //            //,"wChipCode"
    //            //,"wForeignType"
    //            //,"wCapitalType"
    //            //,"wMaxIOUHoldAmt"
    //            //,"wIsMaxIOU"
    //            //,"wCapital"
    //            //,"wOnTableCapitalAmt"
    //            //,"wCapLimitAmt"
    //            ,"wOpenBalanceRemark"

    //            //第二貨幣
    //            //,"btnShowCapitalFxRate"

    //            //本金貨幣
    //            //,"wCapitalCurrCode"
    //            //,"wCapitalFxRate"
    //            //,"wCapitalFxRateDiv"

    //            //客人貨幣
    //            //,"wCustCurrCode"
    //            //,"wCustFxRate"
    //            //,"wCustFxRateDiv"

    //            //結算貨幣
    //            //,"wAmount"

    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            ,"wStatusOperate"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"
    //            //,"wCurrentCapital"

    //            //佔成
    //            //,"wRatio"
    //            //,"wCommRate"
    //            //,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            //,"wCreditDay"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            //,"BtnRatio_Add"

    //            //水錢
    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"

    //            //離枱
    //            //,"wWinLoss"
    //            //,"wRolling"
    //            //,"wPoint"
    //            //,"btnImportRolling"
    //        };

    //        #endregion

    //        // Sperial for "Admin mode"
    //        #region Admin Mode

    //        string[] _Admin_Mode_List = new string[]{
    //            "wSPIOURefNo"
    //            ,"wGunterID"
    //            ,"wPlayType"
    //            ,"wGunterLogin"
    //            ,"wGunterPassword"
    //            //,"wAgentCodeIn"
    //            ,"wExternalAgentCodeName"
    //            ,"wTableName"
    //            ,"wCustCName"
    //            //,"wGameSite"
    //            //,"wCapitalType"
    //            ,"wCapital"
    //            ,"wOnTableCapitalAmt"
    //            ,"wOpenBalanceRemark"
    //            ,"wGameSiteTax"

    //            //第二貨幣
    //            ,"btnShowCapitalFxRate"

    //            //本金貨幣
    //            ,"wCapitalCurrCode"
    //            ,"wCapitalFxRate"
    //            ,"wCapitalFxRateDiv"
    //            ,"wCapitalToCompFxRate"
    //            ,"wCapitalToCompFxRateDiv"

    //            ////客人貨幣
    //            ,"wCustFxRate"
    //            ,"wCustFxRateDiv"
    //            ,"wCustToCompFxRate"
    //            ,"wCustToCompFxRateDiv"
    //            ,"wCustCurrCode"

    //            //結算貨幣
    //            ,"wSettleCurrCode"
    //            ,"wAmount"


    //            //備註
    //            ,"wRemark"
    //            ,"wCapitalTempRemark"
    //            ,"wFollowStaff"
    //            ,"wStatusOperate"
    //            //,"wInDateTime"
    //            //,"wOutDateTime"
    //            //,"wInTime"
    //            //,"wOutTime"
    //            //,"wCurrentCapital"


    //            //佔成
    //            ,"wRatio"
    //            ,"wCommRate"
    //            ,"wDrinkRate"
    //            //,"wDiscountRebateRate"
    //            ,"wCommType"
    //            //,"wAirTicketRebate"
    //            //,"wCompCommRate"
    //            //,"wCompDrinkRate"
    //            //,"wCompDiscountRebateRate"
    //            ,"BtnRatio_Add"
    //            ,"wIsMainIntroduce"
    //            ,"wIsAllowSubmitRatio"

    //            //水錢
    //            //,"InOutCash_Del"
    //            //,"InOutCash_wAmount"
    //            //,"InOutCash_wCustFxRate"
    //            //,"InOutCash_wCustFxRateDiv"
    //            //,"InOutCash_wCustToForeignSiteFxRate"
    //            //,"InOutCash_wCustToForeignSiteFxRateDiv"
    //            //InOutCash_wRemark
    //            //BtnInOutCash_Add

    //            //,"InOutExp_Del"
    //            //,"InOutExp_wAmount"
    //            //,"InOutExp_wCustFxRate"
    //            //,"InOutExp_wCustFxRateDiv"
    //            //,"InOutExp_wCustToForeignSiteFxRate"
    //            //,"InOutExp_wCustToForeignSiteFxRateDiv"
    //            //,"InOutExp_wRemark"
    //            //,"BtnInOutExp_Add"

    //            //離枱
    //            //,"wWinLoss"
    //            //,"wRolling"
    //            //,"wPoint"
    //            //,"btnImportRolling"

    //            ,"btnSettle"
    //        };

    //        #endregion

    //        switch ((OperateStatusType)value) {
    //            case OperateStatusType.NEW_SINGLE:
    //                if (_New_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.NEW_All:
    //                if (_NewAll_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.EDIT:
    //                if (_Edit_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.CANCEL:
    //                if (_Cancel_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.EXIT:
    //                if (_Exit_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.SETTLE:
    //                if (_Settle_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.CONTINUE_NEW:
    //                if (_CONTINUE_New_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.CONTINUE_EDIT:
    //                if (_CONTINUE_Edit_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            case OperateStatusType.ADMINMODE:
    //                if (_Admin_Mode_List.Contains((string)parameter)) {
    //                    return true;
    //                }
    //                break;
    //            default:
    //                return false;
    //        }

    //        return false;

    //    }

    //    public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
    //        if ((bool)value == true)
    //            return "Y";
    //        else
    //            return 'N';
    //    }
    //}
}
