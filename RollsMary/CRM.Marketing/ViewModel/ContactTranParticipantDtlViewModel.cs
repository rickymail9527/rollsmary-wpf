using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel;
using System.Linq;
using System.Windows;

namespace CRM.Marketing.ViewModel {
    public class ContactTranParticipantDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (_UcAgentVM1 != null) {
                _UcAgentVM1.PropertyChanged -= _UcAgentVM1_PropertyChanged;
                _UcAgentVM1.Cleanup();
            }
            _UcAgentVM1 = null;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ContactTranParticipantDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMarketingRepository __repository;
        #endregion

        #region Constructor
        public ContactTranParticipantDtlViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region UC
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM1;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM1 {
            get {
                //Load when using control
                if (_UcAgentVM1 == null) {
                    _UcAgentVM1 = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM1.IncludeTerminate = "I";
                    _UcAgentVM1.VisAgentCodeText = Visibility.Collapsed;
                    _UcAgentVM1.PropertyChanged += _UcAgentVM1_PropertyChanged;
                    _UcAgentVM1.IsPopup = false;
                    _UcAgentVM1.IsShowAgentRemark = false;
                }
                return _UcAgentVM1;
            }
        }



        #endregion

        #region data
        private GetContactTranParticipantResult __ContactTranParticipantResultData = new GetContactTranParticipantResult();
        public GetContactTranParticipantResult ContactTranParticipantResultData {
            get { return __ContactTranParticipantResultData; }
            set {
                Set(() => ContactTranParticipantResultData, ref __ContactTranParticipantResultData, value);
            }
        }
        #endregion

        #region override functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_CONTACTTRANPARTICIPANTDTL;
            ModuleTitle = "CRM_CONTACTTRANPARTICIPANTDTL";
            TitleName = Lang.typeCRM_PARTICIPANT_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            //Default value
            //ContactTranParticipantResultData.wCompNo = LoginInfo.wCompNo;
            //ContactTranParticipantResultData.wDeptCd = LoginInfo.wDept;
            //ContactTranParticipantResultData.wDate = DateTime.UtcNow.AddHours(8);

            //Load data
            //LoadCompany();
            //LoadDepartment();
            //LoadTaskType();
            //LoadStatus();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                LoadContactTranParticipant(ParamIn.bRowID);

            }

            base.Preload();
        }



        public override bool Before_SaveCommand() {
            //if (ContactTranParticipantResultData.wCompNo <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCRMPlace)));
            //    return false;
            //} else if (string.IsNullOrWhiteSpace(ContactTranParticipantResultData.wDeptCd)) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDept)));
            //    return false;
            //} else if (TaskSheetResultData.wDate == null) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDateOption)));
            //    return false;
            //}

            return base.Before_SaveCommand();
        }



        public override void Run_SaveCommand() {
            SetContactTranParticipant();

            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion

        #region load data

        private async void LoadContactTranParticipant(long pRowID) {
            try {

                GetContactTranParticipantRt _rt = new GetContactTranParticipantRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetContactTranParticipantRp _u = await __repository.GetContactTranParticipantAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u != null) {
                        ContactTranParticipantResultData = _u.wLst;
                        UcAgentVM1.IncludeTerminate = "Y";
                        UcAgentVM1.wAgentCodeIn = ContactTranParticipantResultData.wAgentCodeIn;
                        UcAgentVM1.IncludeTerminate = string.Empty;

                    } else {
                        if (ContactTranParticipantResultData != null)
                            ContactTranParticipantResultData = null;

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #endregion
        #region Private functions
        private bool SaveResults() {
            try {

                ContactTranParticipantResultData.wUpdBy = base.UpdateUserRid ?? 0;
                ContactTranParticipantResultData.wUpdDt = DateTime.UtcNow.AddHours(8);

                if (ParamIn.bActionType == ActionType.INSERT) {
                    ContactTranParticipantResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    ContactTranParticipantResultData.wCrtDt = DateTime.UtcNow.AddHours(8);
                    ContactTranParticipantResultData.wContactTranRid = ParamIn.bRowID;
                }


                SetContactTranParticipantRt _rt = new SetContactTranParticipantRt();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;
                GetContactTranParticipantResult[] _lst = new GetContactTranParticipantResult[1];

                _lst[0] = ContactTranParticipantResultData;
                _rt.wLst = _lst;
                _rt.bActionType = Utils.ParseActionType(ParamIn.bActionType);
                SetContactTranParticipantRp _rp = __repository.SetContactTranParticipant(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ContactTranParticipantResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        if (ParamIn.bActionType == ActionType.INSERT)
                            LoadContactTranParticipant(_rp.wLst.FirstOrDefault().RowID);

                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        private void SetContactTranParticipant() {
            if (ContactTranParticipantResultData == null) {
                ContactTranParticipantResultData = new GetContactTranParticipantResult();
            }
            if (string.IsNullOrWhiteSpace(ContactTranParticipantResultData.wAgentCodeIn)) {
                ContactTranParticipantResultData.wAgentCodeIn = "";
            }
            if (ContactTranParticipantResultData.wParticipated == default(char)) {
                ContactTranParticipantResultData.wParticipated = 'N';
            }
            if (ContactTranParticipantResultData.wStatus == default(char)) {
                ContactTranParticipantResultData.wStatus = 'A';
            }

        }

        private void _UcAgentVM1_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    ContactTranParticipantResultData.wAgentCodeIn = _UcAgentVM1.wAgentCodeIn;
                    break;
            }

        }
        #endregion
    }
}
