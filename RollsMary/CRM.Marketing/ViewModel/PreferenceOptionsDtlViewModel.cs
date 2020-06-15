using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Share.ViewModel.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;

namespace CRM.Marketing.ViewModel {

    public class PreferenceOptionsDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PreferenceOptionsDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties

        private bool __acceptMultiple;
        private bool __isActive = true;
        private bool __isNegative;
        private bool __isOthers;
        private bool __isTextInput;
        private char __status;
        private DataList<Option> __parentCdLstData;
        private DataList<Option> __statusLst;
        private GetPreferenceOptionsResult __preferenceOptionsData;
        private CRM.Share.ShareService.GetTaskSheetLst_BaseRt __taskSheetLstRt;
        private IMarketingRepository __repository;
        private string __wParentCd;
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;

        #endregion private properties

        #region public properties

        public bool AcceptMultiple {
            get { return __acceptMultiple; }
            set { Set(() => AcceptMultiple, ref __acceptMultiple, value); }
        }

        public bool IsOthers {
            get { return __isOthers; }
            set { Set(() => IsOthers, ref __isOthers, value); }
        }

        public bool IsTextInput {
            get { return __isTextInput; }
            set { Set(() => IsTextInput, ref __isTextInput, value); }
        }

        public bool IsNegative {
            get { return __isNegative; }
            set { Set(() => IsNegative, ref __isNegative, value); }
        }

        public DataList<Option> ParentCdLstData {
            get { return __parentCdLstData; }
            set { Set(() => ParentCdLstData, ref __parentCdLstData, value); }
        }

        public GetPreferenceOptionsResult PreferenceOptionsData {
            get { return __preferenceOptionsData; }
            set {
                Set(() => PreferenceOptionsData, ref __preferenceOptionsData, value);
                RaisePropertyChanged("GetPreferenceOptionsData");
            }
        }
        private GetPreferenceOptionsResult __oldPreferenceOptionsData;

        public char Status {
            get { return this.__status; }
            set { Set(() => Status, ref __status, value); }
        }

        public DataList<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        public CRM.Share.ShareService.GetTaskSheetLst_BaseRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get { return __ucTaskSheetLstViewModel ?? (__ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel()); }
        }

        public string WParentCd {
            get { return __wParentCd; }
            set { Set(() => WParentCd, ref __wParentCd, value); }
        }
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        #endregion public properties

        #region Function

        public PreferenceOptionsDtlViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            IsTextInput = AcceptMultiple = IsOthers = false;

            PreferenceOptionsData = new GetPreferenceOptionsResult() {
                wPreferenceCd = "",
                wParentCd = "",
                wCName = "",
                wEName = "",
                wStatus = 'T',
                wIsTextInput = 'N',
                wAcceptMultiple = 'N',
                wSeqNo = 0,
                wIsOthers = 'N',
                wIsNegative = 'N'
            };
            __oldPreferenceOptionsData = new GetPreferenceOptionsResult();

            if (ParamIn != null)
                PageActionType = ParamIn.bActionType;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE) && (ParamIn.bData as GetPreferenceOptionsLstResult) != null) {
                LoadPreferenceOptions((ParamIn.bData as GetPreferenceOptionsLstResult).RowID);

                GetPreferenceOptionsResult temp = new GetPreferenceOptionsResult();
                RollsMary.Share.Utils.CopyClassProperties(PreferenceOptionsData, ref temp);
                __oldPreferenceOptionsData = temp;
            } else {
                Status = 'A';
            }

            LoadStatus();
            LoadParentCd();
            base.Preload();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PREFERENCEOPTIONSDTL;
            ModuleTitle = "PREFERENCEOPTIONSDTL";
            TitleName = Lang.typeCRM_PreferenceOptionsDTL_Core;
            base.Set_ViewModel();
        }

        private void LoadParentCd() {
            try {
                DataList<Option> _parentCdListData = new DataList<Option>();
                GetPreferenceOptionsLstRt _rt = new GetPreferenceOptionsLstRt() {
                    pStatus = ' ',
                    pPreferenceCd = "",
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = Int32.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPreferenceOptionsLstRp _u = __repository.GetPreferenceOptionsLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPreferenceOptionsLstResult[] _lst = _u.wLst;

                        foreach (Option _parentCd in _lst.Select(obj => new Option() { Key = obj.wPreferenceCd, Title = obj.wPreferenceCName }).Distinct().OrderBy(obj => obj.Key))
                            _parentCdListData.Add(_parentCd);

                        ParentCdLstData = _parentCdListData;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadPreferenceOptions(long pRowID) {
            try {
                GetPreferenceOptionsRt _rt = new GetPreferenceOptionsRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPreferenceOptionsRp _u = __repository.GetPreferenceOptions(_rt);

                if (_u.msg == "OK") {
                    GetPreferenceOptionsResult[] _lst = _u.wLst;
                    PreferenceOptionsData = _lst.FirstOrDefault();

                    IsTextInput = PreferenceOptionsData.wIsTextInput == 'Y' ? true : false;
                    AcceptMultiple = PreferenceOptionsData.wAcceptMultiple == 'Y' ? true : false;
                    IsOthers = PreferenceOptionsData.wIsOthers == 'Y' ? true : false;
                    IsNegative = PreferenceOptionsData.wIsNegative == 'Y' ? true : false;
                    Status = PreferenceOptionsData.wStatus;
                    if (Status == 'T') {
                        IsActive = false;
                    }
                    WParentCd = PreferenceOptionsData.wParentCd;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadStatus() {
            try {
                DataList<Option> _statusList = new DataList<Option>();

                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel _result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        _statusList.Add(new Option { Title = _result.wTitle, Key = _result.wCode.ToString() });
                }

                StatusLst = _statusList;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        #endregion Function

        #region Command

        public override bool Before_DelCommand() {
            return base.Before_DelCommand();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PreferenceOptionsData.wPreferenceCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPreferenceCd)));
                return false;
            }
            if (string.IsNullOrEmpty(PreferenceOptionsData.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPreferenceCName)));
                return false;
            }
            if (string.IsNullOrEmpty(PreferenceOptionsData.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPreferenceEName)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool _isNoError = SaveResults();
                if (_isNoError) {
                    if (PageActionType == ActionType.INSERT) {
                        PageActionType = ActionType.UPDATE;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Preference Options Details", PageActionType.ToString(), _ex.Message));
            } finally {
                Run_CloseCommand();
                IsBusy = false;
            }

            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                PreferenceOptionsData.wParentCd = WParentCd ?? "";
                PreferenceOptionsData.wIsTextInput = IsTextInput ? 'Y' : 'N';
                PreferenceOptionsData.wAcceptMultiple = AcceptMultiple ? 'Y' : 'N';
                PreferenceOptionsData.wIsOthers = IsOthers ? 'Y' : 'N';
                PreferenceOptionsData.wIsNegative = IsNegative ? 'Y' : 'N';
                PreferenceOptionsData.wStatus = Status;
                PreferenceOptionsData.RecordState = Utils.ParseActionType(PageActionType).ToString();
                PreferenceOptionsData.wCrtBy = (long)LoginInfo.wUserRid;
                PreferenceOptionsData.wCrtDt = Utils.Now;

                SetPreferenceOptionsRt _rt = new SetPreferenceOptionsRt() { bIp = LoginInfo.wCurrentIp };
                GetPreferenceOptionsResult[] _lst = new GetPreferenceOptionsResult[1];
                _lst[0] = PreferenceOptionsData;
                _rt.pLst = _lst;
                SetPreferenceOptionsRp _rp = __repository.SetPreferenceOptions(_rt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Preference Options Details", PageActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0 && PageActionType == ActionType.INSERT)
                        PreferenceOptionsData.RowID = (long)_rp.wLst.FirstOrDefault().RowID;

                    GetPreferenceOptionsResult temp = new GetPreferenceOptionsResult();
                    RollsMary.Share.Utils.CopyClassProperties(PreferenceOptionsData, ref temp);
                    __oldPreferenceOptionsData = temp;

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Preference Options Details", PageActionType.ToString(), _ex.Message));
            }

            return true;
        }

        #endregion Command

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = ComparePreferenceOptionsDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        private bool ComparePreferenceOptionsDtl() {
            if (WParentCd != __oldPreferenceOptionsData.wParentCd)
                return true;
            else if (PreferenceOptionsData.wPreferenceCd != __oldPreferenceOptionsData.wPreferenceCd)
                return true;
            else if (PreferenceOptionsData.wCName != __oldPreferenceOptionsData.wCName)
                return true;
            else if (PreferenceOptionsData.wEName != __oldPreferenceOptionsData.wEName)
                return true;
            else if ((IsTextInput ? 'Y' : 'N') != __oldPreferenceOptionsData.wIsTextInput)
                return true;
            else if ((AcceptMultiple ? 'Y' : 'N') != __oldPreferenceOptionsData.wAcceptMultiple)
                return true;
            else if ((IsOthers ? 'Y' : 'N') != __oldPreferenceOptionsData.wIsOthers)
                return true;
            else if ((IsNegative ? 'Y' : 'N') != __oldPreferenceOptionsData.wIsNegative)
                return true;
            else if (Status != __oldPreferenceOptionsData.wStatus)
                return true;
            else if (PreferenceOptionsData.wSeqNo != __oldPreferenceOptionsData.wSeqNo)
                return true;

            return false;
        }
        #endregion

    }
}