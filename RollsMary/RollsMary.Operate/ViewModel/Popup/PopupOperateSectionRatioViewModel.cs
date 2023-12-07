using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    /// 運營管理Dtl->修改佔成
    /// </summary>
    public class PopupOperateSectionRatioViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateSectionRatioViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        private string __orgOpenAmountStr = "";//開工金額 R#31279 2017-05-08
        private bool __isModifyOpenAmountStr = false;
        private int __haveStaff = 1;//用於判斷是否是黑色的場地(0)，黑色的場地WinLoss<0的時候，Rolling可以為0，新玩法來的，用現金交易交收,默認是1
        #endregion

        #region Constructor
        public PopupOperateSectionRatioViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPERATESECTIONRATIO;
            ModuleTitle = Lang.typePOPUPOPERATESECTIONRATIO_Core;
            TitleName = Lang.typePOPUPOPERATESECTIONRATIO_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is PopupOperateSectionRatioModel) {
                if (((PopupOperateSectionRatioModel)ParamIn.bData).pGetOperateTranDtlLst != null) {
                    OperateTranDtl = ((PopupOperateSectionRatioModel)ParamIn.bData).pGetOperateTranDtlLst;
                    wSeqNo = OperateTranDtl.wSeqNo;
                    wLastSectionNo = OperateTranDtl.wLastSectionNo;
                    TxtNextOnTableCapitalAmt = OperateTranDtl.wCurSectionRealCapital;
                    _IsHavePlaceStaff = ((PopupOperateSectionRatioModel)ParamIn.bData).pIsHavePlaceStaff;
                    __haveStaff = ((PopupOperateSectionRatioModel)ParamIn.bData).pHaveStaff;
                    TxtLastSecondCapital = OperateTranDtl.wLastSecondCapital;
                    TxtLastSecondRolling = OperateTranDtl.wLastSecondRolling;
                    TxtLastSecondWinLoss = OperateTranDtl.wLastSecondWinLoss;
                    //TxtCapital = OperateTranDtl.wCurSectionCapital;
                    TxtCapital = OperateTranDtl.wCurSectionRealCapital;//2017-07-15暫時改成出碼本金,直接用表eOperateTranDtlCapital里面的wCurCapital
                    TxtIntroduceRemark = OperateTranDtl.wIntroduceRemark;
                    TxtOrgRemark = OperateTranDtl.wRemark;
                    __orgOpenAmountStr = OperateTranDtl.wOpenAmountStr;
                    TxtOpenAmountStr = OperateTranDtl.wOpenAmountStr; //開工金額 R#31279 2017-05-08
                }
                if (((PopupOperateSectionRatioModel)ParamIn.bData).pOperateTranCompLst != null && ((PopupOperateSectionRatioModel)ParamIn.bData).pOperateTranCompLst.Count > 0) {
                    ((PopupOperateSectionRatioModel)ParamIn.bData).pOperateTranCompLst.ForEach(r => OperateTranCompLst.Add(new GetOperateTranCompLstResult() {
                        wOperateTranRID = r.wOperateTranRID,
                        wOperateTranDtlRID = r.wOperateTranDtlRID,
                        wOperateCompRID = r.wOperateCompRID,
                        wRatio = r.wRatio,
                        wRatioWithNull = r.wRatio,
                        wCName = r.wCName,
                        wCommRate = r.wCommRate,
                        wIsOutside = r.wIsOutside,
                        wFromApp = r.wFromApp,
                        wCredit = r.wCredit,
                        wCreditBalHKD = r.wCreditBalHKD,
                        wCompGroup = r.wCompGroup,
                        wLock = 'N',
                        wIsMainComp = r.wIsMainComp
                    }));

                    ((PopupOperateSectionRatioModel)ParamIn.bData).pOperateTranCompLst.ForEach(r => OrgOperateTranCompLst.Add(new GetOperateTranCompLstResult() {
                        wOperateTranRID = r.wOperateTranRID,
                        wOperateTranDtlRID = r.wOperateTranDtlRID,
                        wOperateCompRID = r.wOperateCompRID,
                        wRatio = r.wRatio,
                        wRatioWithNull = r.wRatio,
                        wCName = r.wCName,
                        wCommRate = r.wCommRate,
                        wIsOutside = r.wIsOutside,
                        wFromApp = r.wFromApp,
                        wCredit = r.wCredit,
                        wCreditBalHKD = r.wCreditBalHKD,
                        wCompGroup = r.wCompGroup,
                        wLock = 'N',
                        wIsMainComp = r.wIsMainComp
                    }));
                    OnTextLostFocusCommand();
                }

                if (OperateTranDtl != null && OperateTranDtl.wSeqNo == 1) {
                    IsEnabledOpenAmountStr = false;
                }

            }
            //else if (ParamIn != null && ParamIn.bData is GetOperateTranDtl_PLACEResult) {
            //    Set_CommandEnable(CommandLst.SaveCommand, false, true);
            //    DataPreview();
            //    SetControlEnabled(false);
            //    VisOpeTranComp = Visibility.Collapsed;
            //}

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (OperateTranCompLst != null && OperateTranCompLst.Count > 0) {
                foreach (var item in OperateTranCompLst) {
                    item.wRatio = item.wRatioWithNull ?? 0;
                }
            }
            if (TxtRolling == null || TxtWinLoss == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsInputSettleRollingAndWinLossAmt);
                return false;
            } else if (__haveStaff == 1 && TxtWinLoss < 0 && TxtRolling < Math.Abs(TxtWinLoss ?? 0) && !Regex.Split(SysInfo.GetLoginInfoSysParam("OP_ROLLAMT_LOSSAMT_NOT_CHECK_COMPANY", ""), @"\D+").ToList().Contains(OperateTranDtl.wGameSite)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRollAmtCantLessThanlossAmt);
                return false;
            } else if (PercentageTotalVal > OperateTranDtl.wMutiplyPercentage) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrOccupiedRatioLargerThanMultiply);
                return false;
            } else if (PercentageTotalVal != OperateTranDtl.wMutiplyPercentage) {
                //拖數與佔成總數不一
                //無Tick APP派貨
                string[] _status = { "2", "5", "6", "7" };
                //Tick APP派貨, 但 狀態設為 要求開場, 加彩, 離場
                if ((_status.Contains(OperateTranDtl.wStatusOperate))) {
                    if (OperateTranDtl.wStatusOperate == "2" && !((OperateTranDtl.wIsAllowSubmitRatio ?? 'N') == 'Y')) {
                        OnAddRatioCommand();
                        //IsEnableIsAllowSubmitRatio = false;
                        // IsEnableCbStatusOpearate = false;
                        IsEnableLbOpeTranComp = true;
                    }
                    ShowMessage(DialogType.Caution, Lang.global_msgErrOperateWrongRatio);
                    return false;
                }
            } else if (TxtNextOnTableCapitalAmt == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsInputNextOnTableCapitalAmt);
                return false;
            }

            //判斷佔成是否有修改
            bool _compRatioIsChged = false;
            List<GetOperateTranCompLstResult> _newOperateTranCompLst = OperateTranCompLst.Where(q => q.wRatio > 0).ToList();
            if (_newOperateTranCompLst != null && _newOperateTranCompLst.Count > 0) {
                foreach (GetOperateTranCompLstResult _tempResult in _newOperateTranCompLst) {
                    GetOperateTranCompLstResult _orgResult = OrgOperateTranCompLst.Where(s => s.wOperateCompRID == _tempResult.wOperateCompRID).FirstOrDefault();
                    if (_orgResult == null || _orgResult.wRatio != _tempResult.wRatio) {
                        _compRatioIsChged = true;
                        break;
                    }
                }
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgErrOperateWrongRatio);
                return false;
            }

            if (_compRatioIsChged == false) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrNeedMotifyRatio);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region properties

        public GetOperateTranDtlResult OperateTranDtl;
        //public GetOperateTranDtlResult NewOperateTranDtl;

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

        private decimal? _TxtCapital;
        public decimal? TxtCapital {
            get {

                return _TxtCapital;
            }
            set { Set(() => TxtCapital, ref _TxtCapital, value); }
        }

        private decimal? _TxtRolling;
        public decimal? TxtRolling {
            get {

                return _TxtRolling;
            }
            set { Set(() => TxtRolling, ref _TxtRolling, value); }
        }

        private decimal? _TxtWinLoss;
        public decimal? TxtWinLoss {
            get {

                return _TxtWinLoss;
            }
            set {
                Set(() => TxtWinLoss, ref _TxtWinLoss, value);
                if (OperateTranDtl != null) {
                    TxtNextOnTableCapitalAmt = OperateTranDtl.wCurSectionRealCapital + TxtCapitalTemp + TxtWinLoss ?? 0;
                }
            }
        }

        private decimal _TxtCapitalTemp;
        public decimal TxtCapitalTemp {
            get {

                return _TxtCapitalTemp;
            }
            set {
                Set(() => TxtCapitalTemp, ref _TxtCapitalTemp, value);
                if (OperateTranDtl != null) {
                    TxtNextOnTableCapitalAmt = OperateTranDtl.wCurSectionRealCapital + TxtCapitalTemp + TxtWinLoss ?? 0;

                    if (OperateTranDtl.wSeqNo > 1) {//第二場開始才有開工金額
                        if (__isModifyOpenAmountStr == false) {//如果沒有修改開工金額
                            TxtOpenAmountStr = __orgOpenAmountStr + (TxtCapitalTemp > 0 ? (" + " + Func.GetValueByBase(TxtCapitalTemp).ToString(ConstantString.STR_AMT_FORMAT)) : string.Empty);
                        }
                    }
                }
            }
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

        private string _TxtCapitalTempRemark;
        public string TxtCapitalTempRemark {
            get {

                return _TxtCapitalTempRemark;
            }
            set { Set(() => TxtCapitalTempRemark, ref _TxtCapitalTempRemark, value); }
        }

        private string _TxtGunterPassword;
        public string TxtGunterPassword {
            get {

                return _TxtGunterPassword;
            }
            set { Set(() => TxtGunterPassword, ref _TxtGunterPassword, value); }
        }

        private decimal? _TxtNextOnTableCapitalAmt;
        public decimal? TxtNextOnTableCapitalAmt {
            get {

                return _TxtNextOnTableCapitalAmt;
            }
            set { Set(() => TxtNextOnTableCapitalAmt, ref _TxtNextOnTableCapitalAmt, value); }
        }

        private int _wSeqNo;
        public int wSeqNo {
            get {

                return _wSeqNo;
            }
            set { Set(() => wSeqNo, ref _wSeqNo, value); }
        }

        private int _wLastSectionNo;
        public int wLastSectionNo {
            get {

                return _wLastSectionNo;
            }
            set { Set(() => wLastSectionNo, ref _wLastSectionNo, value); }
        }

        //private char _ChkIsMainIntroduce;
        //public char ChkIsMainIntroduce {
        //    get {

        //        return _ChkIsMainIntroduce;
        //    }
        //    set { Set(() => ChkIsMainIntroduce, ref _ChkIsMainIntroduce, value); }
        //}

        //private char _ChkIsAllowSubmitRatio;
        //public char ChkIsAllowSubmitRatio {
        //    get {

        //        return _ChkIsAllowSubmitRatio;
        //    }
        //    set { Set(() => ChkIsAllowSubmitRatio, ref _ChkIsAllowSubmitRatio, value); }
        //}

        //private bool _IsEnableChkIsMainIntroduce = true;
        //public bool IsEnableChkIsMainIntroduce {
        //    get {
        //        return _IsEnableChkIsMainIntroduce;
        //    }
        //    set {
        //        Set(() => IsEnableChkIsMainIntroduce, ref _IsEnableChkIsMainIntroduce, value);
        //    }
        //}

        //private bool _IsEnableIsAllowSubmitRatio = true;
        //public bool IsEnableIsAllowSubmitRatio {
        //    get {
        //        return _IsEnableIsAllowSubmitRatio;
        //    }
        //    set {
        //        Set(() => IsEnableIsAllowSubmitRatio, ref _IsEnableIsAllowSubmitRatio, value);
        //    }
        //}

        //上一局本金
        private decimal? _TxtLastSecondCapital;
        public decimal? TxtLastSecondCapital {
            get {

                return _TxtLastSecondCapital;
            }
            set { Set(() => TxtLastSecondCapital, ref _TxtLastSecondCapital, value); }
        }

        //上一局轉碼數
        private decimal? _TxtLastSecondRolling;
        public decimal? TxtLastSecondRolling {
            get {

                return _TxtLastSecondRolling;
            }
            set { Set(() => TxtLastSecondRolling, ref _TxtLastSecondRolling, value); }
        }

        //上一局上下數
        private decimal? _TxtLastSecondWinLoss;
        public decimal? TxtLastSecondWinLoss {
            get {

                return _TxtLastSecondWinLoss;
            }
            set { Set(() => TxtLastSecondWinLoss, ref _TxtLastSecondWinLoss, value); }
        }

        //來貨人備註
        private string _TxtIntroduceRemark;
        public string TxtIntroduceRemark {
            get {

                return _TxtIntroduceRemark;
            }
            set { Set(() => TxtIntroduceRemark, ref _TxtIntroduceRemark, value); }
        }

        //原備註
        private string _TxtOrgRemark;
        public string TxtOrgRemark {
            get {

                return _TxtOrgRemark;
            }
            set { Set(() => TxtOrgRemark, ref _TxtOrgRemark, value); }
        }

        //新佔成備註
        private string _TxtNewRatioRemark;
        public string TxtNewRatioRemark {
            get {

                return _TxtNewRatioRemark;
            }
            set { Set(() => TxtNewRatioRemark, ref _TxtNewRatioRemark, value); }
        }

        //開工金額
        private string _TxtOpenAmountStr;
        public string TxtOpenAmountStr {
            get {

                return _TxtOpenAmountStr;
            }
            set {
                Set(() => TxtOpenAmountStr, ref _TxtOpenAmountStr, value);
                if (TxtOpenAmountStr != (__orgOpenAmountStr + (TxtCapitalTemp > 0 ? (" + " + Func.GetValueByBase(TxtCapitalTemp).ToString(ConstantString.STR_AMT_FORMAT)) : string.Empty))) {
                    __isModifyOpenAmountStr = true;
                }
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

        private bool _IsEnableTbGunterPassword = true;
        public bool IsEnableTbGunterPassword {
            get {
                return _IsEnableTbGunterPassword;
            }
            set {
                Set(() => IsEnableTbGunterPassword, ref _IsEnableTbGunterPassword, value);
            }
        }

        private bool _IsRationEnabled = true;
        public bool IsRationEnabled {
            get {
                return _IsRationEnabled;
            }
            set {
                Set(() => IsRationEnabled, ref _IsRationEnabled, value);
            }
        }

        private bool _IsThisSectionEnabled = true;
        public bool IsThisSectionEnabled {
            get {
                return _IsThisSectionEnabled;
            }
            set {
                Set(() => IsThisSectionEnabled, ref _IsThisSectionEnabled, value);
            }
        }

        private bool _IsEnabledOpenAmountStr = true;
        public bool IsEnabledOpenAmountStr {
            get {
                return _IsEnabledOpenAmountStr;
            }
            set {
                Set(() => IsEnabledOpenAmountStr, ref _IsEnabledOpenAmountStr, value);
            }
        }

        private Visibility _VisThisSection = Visibility.Visible;
        public Visibility VisThisSection {
            get {
                return _VisThisSection;
            }
            set {
                Set(() => VisThisSection, ref _VisThisSection, value);
            }
        }

        private Visibility _VisLastSection = Visibility.Collapsed;
        public Visibility VisLastSection {
            get {
                return _VisLastSection;
            }
            set {
                Set(() => VisLastSection, ref _VisLastSection, value);
            }
        }


        private Visibility _VisRectangle = Visibility.Visible;
        public Visibility VisRectangle {
            get {
                return _VisRectangle;
            }
            set {
                Set(() => VisRectangle, ref _VisRectangle, value);
            }
        }

        private Visibility _VisOpeTranComp = Visibility.Visible;
        public Visibility VisOpeTranComp {
            get {
                return _VisOpeTranComp;
            }
            set {
                Set(() => VisOpeTranComp, ref _VisOpeTranComp, value);
            }
        }

        private bool _IsHavePlaceStaff = false;
        #endregion

        #region Command
        private ICommand _NumWinLoseAndRollingLostFocusCommmand;
        public ICommand NumWinLoseAndRollingLostFocusCommmand {
            get {
                if (_NumWinLoseAndRollingLostFocusCommmand == null) {
                    _NumWinLoseAndRollingLostFocusCommmand = new RelayCommand(OnNumWinLoseAndRollingLostFocusCommmand);
                }
                return _NumWinLoseAndRollingLostFocusCommmand;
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
        private ICommand _AddRatioCommand;
        public ICommand AddRatioCommand {
            get {
                if (_AddRatioCommand == null) {
                    _AddRatioCommand = new RelayCommand(OnAddRatioCommand);
                }
                return _AddRatioCommand;
            }
        }
        #endregion

        #region function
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
                    if (OperateTranDtl == null || PageActionType == ActionType.INSERT) {
                        _pOperateTranRID = 0;
                        _pOperateTranDtlRID = 0;
                    } else {
                        _pOperateTranRID = OperateTranDtl.wOperateTranRID;
                        _pOperateTranDtlRID = OperateTranDtl.RowID;
                    }

                    List<GetOperateTranCompLstResult> _originalOperateTranCompLstResult = new List<GetOperateTranCompLstResult>();
                    List<GetOperateTranCompLstResult> _newOperateTranCompLstResult = new List<GetOperateTranCompLstResult>();
                    decimal _tmpRatio = 0;
                    decimal _compCommRate = 0;
                    _originalOperateTranCompLstResult = OperateTranCompLst.ToList();

                    long[] _fromAppComp = _originalOperateTranCompLstResult.Where(q => !q.wCanEditRatio).Select(q => q.wOperateCompRID).Distinct().ToArray();
                    if (_fromAppComp.Count() > 0) {
                        _selectedOperateCompLstResult = new ObservableCollection<GetOperateCompLstResult>(_selectedOperateCompLstResult.Where(q => !_fromAppComp.Contains(q.RowID)).ToList());
                    }

                    foreach (GetOperateCompLstResult _data in _selectedOperateCompLstResult) {
                        _tmpRatio = 0;
                        _compCommRate = LoginInfo.wOperateCompCommRate;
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
                            wIsMainComp = _data.wIsMainComp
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

        private void OnTextLostFocusCommand() {
            RaisePropertyChanged("PercentageTotalVal");
        }

        private void OnNumWinLoseAndRollingLostFocusCommmand() {
            //2020-02-19黑色的場地WinLoss<0的時候，Rolling可以為0，新玩法來的，用現金交易交收
            if (__haveStaff == 1 && OperateTranDtl.wWinLoss < 0 && OperateTranDtl.wRolling < Math.Abs(OperateTranDtl.wWinLoss) && !Regex.Split(SysInfo.GetLoginInfoSysParam("OP_ROLLAMT_LOSSAMT_NOT_CHECK_COMPANY", ""), @"\D+").ToList().Contains(OperateTranDtl.wGameSite)) {
                ShowMessage(DialogType.Information, Lang.global_msgErrRollAmtCantLessThanlossAmt);
            }

        }

        private async void SaveData() {
            List<GetOperateTranCompLstResult> _getOperateTranCompLst = new List<GetOperateTranCompLstResult>();
            OperateTranCompLst.Where(q => q.wRatio > 0).ToList().ForEach(r => _getOperateTranCompLst.Add(r));
            SetOperateTranSectionRt pRt = new SetOperateTranSectionRt() {
                pCompNo = OperateTranDtl.wCompNo,
                pOperateTranDtlRID = OperateTranDtl.RowID,
                pOperateTranCompLst = _getOperateTranCompLst.ToArray(),
                pOperateTranCompChgLst = string.Join(",", GetCompChgLst()),
                pCurrentSectionNo = OperateTranDtl.wLastSectionNo,
                pCurrentSectionRolling = TxtRolling ?? 0,
                pCurrentSectionWinLoss = TxtWinLoss ?? 0,
                pNextCapitalTemp = TxtCapitalTemp,
                pNextCapitalTempRemark = TxtCapitalTempRemark ?? "",
                pDefaultMainCompNo = Convert.ToInt16(LoginInfo.wCompMainNo),
                pUpdBy = base.UpdateUserRid ?? 0,
                pNextOnTableCapitalAmt = TxtNextOnTableCapitalAmt ?? 0,
                pGunterPassword = TxtGunterPassword,
                pIsHavePlaceStaff = _IsHavePlaceStaff,
                pCurrentSectionRemark = TxtOrgRemark,//原備註
                pNextRemark = TxtNewRatioRemark,//新佔成備註
                pIntroduceRemark = TxtIntroduceRemark,//來貨人備註
                pOpenAmountStr = TxtOpenAmountStr//開工金額

            };
            IsBusy = true;
            try {
                SetOperateTranSectionRp _rp = await __repositoryDb.SetOperateTranSection(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wOpeateTranDtlResult != null && !_IsHavePlaceStaff) {
                        SendSMS(_rp.wOpeateTranDtlResult);
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        //private async void DataPreview() {
        //    GetOperateTranDtl_PLACEResult _placeResult = ParamIn.bData as GetOperateTranDtl_PLACEResult;
        //    GetOperateTranSectionTempForCheckRt _rt = new GetOperateTranSectionTempForCheckRt() {
        //        pOperateTranDtlRID = _placeResult.RowID,
        //        pLastSectionNo = _placeResult.wLastSectionNo,
        //        pStatusPlace = _placeResult.wStatusPlace
        //    };


        //    try {
        //        GetOperateTranSectionTempForCheckRp _rp = await __repositoryDb.GetOperateTranSectionTempForCheckAsync(_rt);

        //        if (_rp.msg == "OK") {
        //            if (_rp.wRecordCount > 0) {

        //                GetOperateTranSectionTempForCheckResult _lst = _rp.wLst.FirstOrDefault();

        //                wSeqNo = _placeResult.wSeqNo;
        //                wLastSectionNo = _placeResult.wLastSectionNo;

        //                //本局
        //                TxtCapital = _lst.wCapital;
        //                TxtRolling = _lst.wCurrentSectionRolling;
        //                TxtWinLoss = _lst.wCurrentSectionWinLoss;
        //                TxtOrgRemark = _lst.wCurrentSectionRemark;

        //                //上一局
        //                TxtLastSecondCapital = _lst.wLastSecondCapital;
        //                TxtLastSecondRolling = _lst.wLastSecondRolling;
        //                TxtLastSecondWinLoss = _lst.wLastSecondWinLoss;

        //                //下一局
        //                TxtCapitalTemp = _lst.wNextCapitalTemp ?? 0;
        //                TxtNextOnTableCapitalAmt = _lst.wNextOnTableCapitalAmt;
        //                TxtGunterPassword = _lst.wGunterPassword;
        //                TxtIntroduceRemark = _lst.wIntroduceRemark;
        //                TxtNewRatioRemark = _lst.wNextRemark;
        //                TxtCapitalTempRemark = _lst.wNextCapitalTempRemark;


        //            } else {
        //                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //            }


        //        } else {
        //            ShowMessage(DialogType.Error, _rp.msg);

        //        }
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);

        //    }


        //}

        private void SendSMS(GetOperateTranDtlResult pResult) {
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算
            string _smsType = "";
            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            ////修改佔成局數會有變化, 所以需要發離場SMS.
            ////注意：從第一場的第二局開始離場SMS的template是SMS_OPERATE_CLOSECONT
            //if (wSeqNo > 1 || (wSeqNo == 1 && wLastSectionNo > 1)) {
            //    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
            //} else {
            //    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
            //}

            //如果是修改佔成的l離場，直接用開場的template
            _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;

            if (!string.IsNullOrEmpty(_smsType)) {
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;
                _smsModel.SMSType = _smsType;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pResult.RowID;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                _smsModel.pSectionNo = wLastSectionNo;
                _smsModel.pIsUpdateRatio = true;
                _smsModelList.Add(_smsModel);
            }

            //加彩SMS
            if (TxtCapitalTemp > 0) {
                _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;
                _smsModel.SMSType = _smsType;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pResult.RowID;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                _smsModel.pSectionNo = pResult.wLastSectionNo;
                _smsModel.pIsUpdateRatio = true;
                _smsModelList.Add(_smsModel);
            }

            //1.佔成改變TEMPLATE 是跟原來的...跟開場SMS 一樣的但在最頂加一條叫[更正]
            //2.只有佔成有改變的營運公司才需要收...不變的公司...不用收...來貨人 & SMS的管理層也需要收
            //3.除了第一局的設定中修改佔成不需要發SMS ,其他任何情況只要有修改佔成就發SMS
            List<long> _operateCompChgIDLst = null;
            List<long> _operateDelCompRIDLst = null;
            List<GetOperateTranCompLstResult> _newOperateTranCompLst = OperateTranCompLst.Where(q => q.wRatio > 0).ToList();
            if (_newOperateTranCompLst != null && _newOperateTranCompLst.Count > 0) {
                _operateCompChgIDLst = new List<long>();
                //修改了佔成，需要發SMS
                foreach (GetOperateTranCompLstResult _tempResult in _newOperateTranCompLst) {
                    GetOperateTranCompLstResult _orgResult = OrgOperateTranCompLst.Where(s => s.wOperateCompRID == _tempResult.wOperateCompRID).FirstOrDefault();
                    if (_orgResult == null || _orgResult.wRatio != _tempResult.wRatio) {
                        _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
                    }
                }
            }
            //2017.2.7新開局的時候不需要考慮去掉佔成的營運公司
            //添加去掉佔成的營運公司
            //if (OrgOperateTranCompLst != null && OrgOperateTranCompLst.Count > 0) {
            //    if (_operateCompChgIDLst == null) {
            //        _operateCompChgIDLst = new List<long>();
            //    }
            //    _operateDelCompRIDLst = new List<long>();
            //    foreach (GetOperateTranCompLstResult _tempResult in OrgOperateTranCompLst) {
            //        if (_newOperateTranCompLst != null && _newOperateTranCompLst.Count > 0) {
            //            GetOperateTranCompLstResult _newResult = _newOperateTranCompLst.Where(s => s.wOperateCompRID == _tempResult.wOperateCompRID).FirstOrDefault();
            //            if (_newResult == null) {
            //                _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
            //                _operateDelCompRIDLst.Add(_tempResult.wOperateCompRID);
            //            }
            //        } else {
            //            _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
            //            _operateDelCompRIDLst.Add(_tempResult.wOperateCompRID);
            //        }
            //    }
            //}


            //2017.6.26 修成的sms暫時不發送
            //if (_operateCompChgIDLst != null && _operateCompChgIDLst.Count > 0) {
            //    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            //    _smsModel.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;
            //    _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_UPRATIO;
            //    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            //    _smsModel.ActionType = 'I';
            //    _smsModel.RowID = pResult.RowID;
            //    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            //    _smsModel.pIsUpdateRatio = true;
            //    _smsModel.pSectionNo = pResult.wLastSectionNo;
            //    _smsModelList.Add(_smsModel);
            //}

            ////修改佔成局數會有變化, 所以需要發離場SMS.
            ////注意：從第一場的第二局開始開場的SMS的template是SMS_OPERATE_CLOSECONT
            //if (wSeqNo > 1 || (wSeqNo == 1 && pResult.wLastSectionNo > 1)) {
            //    _smsType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
            //} else {
            //    _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
            //}

            //如果是修改佔成的開場，直接用開場的template
            _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;

            if (_smsType != null) {
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = OperateTranDtl.wAgentCodeIn;
                _smsModel.SMSType = _smsType;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pResult.RowID;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                _smsModel.pSectionNo = pResult.wLastSectionNo;
                _smsModel.pIsUpdateRatio = true;
                _smsModelList.Add(_smsModel);
            }

            if (_smsModelList != null && _smsModelList.Count > 0) {
                SendSMSOperateDb(_smsModelList, false, _operateCompChgIDLst, _operateDelCompRIDLst);
            }
        }

        private List<long> GetCompChgLst() {
            List<long> _operateCompChgIDLst = null;

            List<GetOperateTranCompLstResult> _newOperateTranCompLst = OperateTranCompLst.Where(q => q.wRatio > 0).ToList();
            if (_newOperateTranCompLst != null && _newOperateTranCompLst.Count > 0) {
                _operateCompChgIDLst = new List<long>();
                //修改了佔成，需要發SMS
                foreach (GetOperateTranCompLstResult _tempResult in _newOperateTranCompLst) {
                    GetOperateTranCompLstResult _orgResult = OrgOperateTranCompLst.Where(s => s.wOperateCompRID == _tempResult.wOperateCompRID).FirstOrDefault();
                    if (_orgResult == null || _orgResult.wRatio != _tempResult.wRatio) {
                        _operateCompChgIDLst.Add(_tempResult.wOperateCompRID);
                    }
                }
            }
            return _operateCompChgIDLst;
        }

        private void SetControlEnabled(bool isEnabled) {
            IsThisSectionEnabled = isEnabled;
            IsRationEnabled = isEnabled;
        }

        #endregion
    }
}