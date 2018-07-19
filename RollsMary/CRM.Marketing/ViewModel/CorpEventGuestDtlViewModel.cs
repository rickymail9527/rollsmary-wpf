using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Marketing.ViewModel {

    /// <summary>
    /// CRM > 市場 > 節目管理 
    /// </summary>
    public class CorpEventGuestDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CorpEventGuestDtlViewModel>(TypeKey);
            /**************************************************************/

        }

        #region private properties
        private IMarketingRepository _repository;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        private char _status;
        public char Status {
            get { return this._status; }
            set {
                Set(() => Status, ref _status, value);
            }
        }



        private long _CorpEventRid;
        public long CorpEventRid {
            get { return this._CorpEventRid; }
            set {
                Set(() => CorpEventRid, ref _CorpEventRid, value);

            }
        }

        private string _CorpEventName;
        public string CorpEventName {
            get { return this._CorpEventName; }
            set {
                Set(() => CorpEventName, ref _CorpEventName, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private bool __isCfmGuestAttendEnable = true;
        public bool IsCfmGuestAttendEnable {
            get { return __isCfmGuestAttendEnable; }
            set {
                Set(() => IsCfmGuestAttendEnable, ref __isCfmGuestAttendEnable, value);
            }
        }
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                }
                return _UcAgentVM;
            }
        }

        private GetCorpEventGuestResult __CorpEventGuestResultData;
        public GetCorpEventGuestResult CorpEventGuestResultData {
            get { return __CorpEventGuestResultData; }
            set {
                Set(() => CorpEventGuestResultData, ref __CorpEventGuestResultData, value);
                RaisePropertyChanged("GetCorpEventGuestResultData");
            }
        }

        private ObservableCollection<GetCorpEventAgentLstResult> __CorpEventAgentLstData;
        public ObservableCollection<GetCorpEventAgentLstResult> CorpEventAgentLstData {
            get { return __CorpEventAgentLstData; }
            set { Set(() => CorpEventAgentLstData, ref __CorpEventAgentLstData, value); }
        }

        private ObservableCollection<GetCorpEventGuestLstResult> __CorpEventGuestLstData;
        public ObservableCollection<GetCorpEventGuestLstResult> CorpEventGuestLstData {
            get { return __CorpEventGuestLstData; }
            set { Set(() => CorpEventGuestLstData, ref __CorpEventGuestLstData, value); }
        }









        public CorpEventGuestDtlViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CORPEVENTGUESTDTL;
            ModuleTitle = "CORPEVENTGUESTDTL";
            TitleName = Lang.typeCORPEVENTGUESTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsEnable = true;
            UcAgentVM.wAgentCodeText = Lang.txtAgentCode;
            UcAgentVM.wIsEnabled = false;
            CorpEventGuestResultData = new GetCorpEventGuestResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if ((ParamIn.bData as GetCorpEventGuestLstResult) != null) {
                    if (ParamIn.bRowID > 0) {
                        LoadCorpEventGuest(ParamIn.bRowID);
                    } else {
                        Status = 'A';
                    }
                } else {
                    Status = 'A';
                }
            } else {
                if ((ParamIn.bData as GetCorpEventAgentResult) != null) {
                    CorpEventRid = (ParamIn.bData as GetCorpEventAgentResult).wCorpEventRid;
                } else if ((ParamIn.bData as GetCorpEventAgentLstResult) != null) {
                    CorpEventRid = (ParamIn.bData as GetCorpEventAgentLstResult).wCorpEventRid;
                }

                Status = 'A';
            }
            if ((ParamIn.bType != null) && ParamIn.bType != "ATTEND") {
                CorpEventGuestResultData.wCfmGuestAttend = 0;
                IsCfmGuestAttendEnable = false;
            }
            UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            CorpEventName = ParamIn.bRefNo;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            LoadStatus();
            //LoadCategory();
            //LoadSubCategory();
            base.Preload();
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(CorpEventGuestResultData.wGuestName) || CorpEventGuestResultData.wGuestName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wGuestName)));
                return false;
            } else if (CorpEventGuestResultData.wGuestInvited < CorpEventGuestResultData.wGuestAttend) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgOverMaxValue, string.Concat(Lang.wGuestAttend), Lang.wGuestInvited));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Guest Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                CorpEventGuestResultData.wCorpEventRid = CorpEventRid;
                CorpEventGuestResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                CorpEventGuestResultData.wStatus = Status;
                CorpEventGuestResultData.wUpdBy = (long)LoginInfo.wUserRid;
                CorpEventGuestResultData.wRemark = CorpEventGuestResultData.wRemark ?? "";

                SetCorpEventGuestRt _rt = new SetCorpEventGuestRt() { bIp = LoginInfo.wCurrentIp };
                GetCorpEventGuestResult[] _lst = new GetCorpEventGuestResult[1];
                _lst[0] = CorpEventGuestResultData;
                _rt.pLst = _lst;
                SetCorpEventGuestRp _rp = _repository.SetCorpEventGuest(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Guest Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Guest Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private async void LoadCorpEventGuest(long pRowID) {
            try {

                GetCorpEventGuestRt _rt = new GetCorpEventGuestRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCorpEventGuestRp _u = await _repository.GetCorpEventGuestAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetCorpEventGuestResult[] _lst = _u.wLst;
                        CorpEventGuestResultData = _lst.FirstOrDefault();
                        CorpEventRid = CorpEventGuestResultData.wCorpEventRid;
                        //ResponseType = CorpEventGuestResultData.wResponseType;
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.wIsEnabled = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = CorpEventGuestResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        Status = CorpEventGuestResultData.wStatus;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                //statusList.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }


    }

}
