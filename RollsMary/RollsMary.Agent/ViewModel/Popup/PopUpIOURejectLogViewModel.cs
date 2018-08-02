using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopUpIOURejectLogViewModel : ViewModelBase {
        #region properties
        private IAgentRepository __repository;

        private string __AgentCodeIn;

        private List<Option> __rejectReason;

        private Option __selectedReason;

        private List<Option> __approvedBy;

        private Option __selectedApprovedby;

        private string __customContent;

        private int __captial;

        private bool __showAgentCreditInfo;

        private bool __showUpLvlAgentCreditInfo;

        private UcCustomerViewModel __ucCustomerVM;

        private UcAgentAuthViewModel __ucAgentAuthVM;

        private bool __isOwner;

        private bool __isTelbCustomer;

        private bool __isCustomer;

        private bool __isAuth;

        private string __telbCustomerID;
        #endregion
        #region getter and setter
        public List<Option> RejectReason {
            get { return __rejectReason; }
            set { Set(() => RejectReason, ref __rejectReason, value); }
        }


        public Option SelectedReason {
            get { return __selectedReason; }
            set {
                Set(() => SelectedReason, ref __selectedReason, value);
                //if (RejectReason != null && value != null && value.Key != "Other") {
                //    this.RejectReason.ForEach(x => x.wDescr = "");
                //}
            }
        }


        public List<Option> ApprovedBy {
            get { return __approvedBy; }
            set { Set(() => ApprovedBy, ref __approvedBy, value); }
        }

        public Option SelectedApprovedBy {
            get { return __selectedApprovedby; }
            set {
                Set(() => SelectedApprovedBy, ref __selectedApprovedby, value);
            }
        }

        public bool ShowAgentCreditInfo {
            get { return __showAgentCreditInfo; }
            set {
                if (value == true && ShowAgentCreditInfo == true) {
                    Set(() => ShowAgentCreditInfo, ref __showAgentCreditInfo, false);
                } else {
                    Set(() => ShowAgentCreditInfo, ref __showAgentCreditInfo, value);
                }

            }
        }

        public bool ShowUpLvlAgentCreditInfo {
            get { return __showUpLvlAgentCreditInfo; }
            set {
                if (value == true && ShowUpLvlAgentCreditInfo == true) {
                    Set(() => ShowUpLvlAgentCreditInfo, ref __showUpLvlAgentCreditInfo, false);
                } else {
                    Set(() => ShowUpLvlAgentCreditInfo, ref __showUpLvlAgentCreditInfo, value);
                }
            }
        }

        public int Captial {
            get { return __captial; }
            set { Set(() => Captial, ref __captial, value); }
        }

        public string CustomContent {
            get { return __customContent; }
            set { Set(() => CustomContent, ref __customContent, value); }
        }

        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                }
                return __ucCustomerVM;
            }
        }

        public UcAgentAuthViewModel UcAgentAuthVM {
            get {
                if (__ucAgentAuthVM == null) {
                    __ucAgentAuthVM = new UcAgentAuthViewModel() { };
                }
                return __ucAgentAuthVM;
            }
        }

        public bool IsOwner {
            get { return __isOwner; }
            set { Set(() => IsOwner, ref __isOwner, value); }
        }

        public bool IsTelbCustomer {
            get { return __isTelbCustomer; }
            set { Set(() => IsTelbCustomer, ref __isTelbCustomer, value); }
        }

        public bool IsCustomer {
            get { return __isCustomer; }
            set {
                Set(() => IsCustomer, ref __isCustomer, value);
                UcCustomerVM.wIsEnabled = IsCustomer;
            }
        }

        public bool IsAtuh {
            get { return __isAuth; }
            set {
                Set(() => IsAtuh, ref __isAuth, value);
                UcAgentAuthVM.wIsEnabled = IsAtuh;
            }
        }

        public string TelbCustomerID {
            get { return __telbCustomerID; }
            set { Set(() => TelbCustomerID, ref __telbCustomerID, value); }
        }
        #endregion

        #region propertyChange
        private void SelectedOption_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            switch (e.PropertyName) {

                case "SelectedReason":
                    this.RejectReason.ForEach(x => x.wDescr = "");
                    break;

                case "SelectedApprovedBy":
                    this.ApprovedBy.ForEach(x => x.wDescr = "");
                    break;

                case "IsOwner":
                case "IsTelbCustomer":
                case "IsCustomer":
                case "IsAtuh":
                    UcCustomerVM.wCustCName = "";
                    UcAgentAuthVM.wAuthCName = "";
                    TelbCustomerID = "";
                    break;

            }
        }
        #endregion

        #region public functions
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpIOURejectLogViewModel>(TypeKey);
        }
        public PopUpIOURejectLogViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPIOUREJECT;
            ModuleTitle = Lang.txtIOURejctLog;
            TitleName = Lang.txtIOURejctLog;
            this.PropertyChanged += SelectedOption_PropertyChanged;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                __AgentCodeIn = ParamIn.bAgentCodeIn;
            }
            RejectReason = new List<Option>();
            ApprovedBy = new List<Option>();
            RejectReason = IOURejectReasonOptLst.Options.ConvertAll(x => Utils.CloneObject(x) as Option); ;
            ApprovedBy = IOURejectApprovedByOptLst.Options.ConvertAll(x => Utils.CloneObject(x) as Option);
            ApprovedBy.ForEach(x => {
                if (x.Key == "DEVELOP" || x.Key == "OTHER") {
                    x.IsEnabled = true;
                } else {
                    x.IsEnabled = false;
                }
            });

            UcCustomerVM.wAgentCodeIn = UcAgentAuthVM.wAgentCodeIn = __AgentCodeIn;
            UcCustomerVM.wIsEnabled = UcAgentAuthVM.wIsEnabled = false;
            base.Preload();
        }

        public override bool Before_PreviewCommand() {
            if (SelectedReason == null) {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            }

            if (SelectedApprovedBy == null) {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            }
            if (!((IsCustomer && UcCustomerVM.wCustomerRID != null) || IsOwner || (IsAtuh && UcAgentAuthVM.wAuthAgentCodeIn != null) || (IsTelbCustomer && TelbCustomerID != ""))) {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            }

            if (!(ShowAgentCreditInfo || ShowUpLvlAgentCreditInfo)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            }
            if (Captial <= 0) {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            }


            return base.Before_PreviewCommand();
        }

        public async void SetIOURejectLog() {
            string _pRole = "";
            if (IsAtuh) {
                _pRole = "OWNER";
            } else if (IsCustomer) {
                _pRole = "CUSTOMER";
            } else if (IsAtuh) {
                _pRole = "AUTH";
            } else if (IsTelbCustomer) {
                _pRole = "TELEBET";
            }

            GetIOURejectLogResult IOURejectData = new GetIOURejectLogResult {
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wCompNo = LoginInfo.wCompNo,
                wType = SelectedReason.Key,
                wReason = SelectedReason.wDescr,
                wAppByType = SelectedApprovedBy.Key,
                wApprovedBy = SelectedApprovedBy.wDescr,
                wRole = _pRole,
                wAgentCodeIn = __AgentCodeIn,
                wAgentCodeIn_Auth = UcAgentAuthVM.wAuthAgentCodeIn ?? "",
                wCustomer = UcCustomerVM.wCustomerRID ?? 0,
                wTelbCustomerID = TelbCustomerID ?? "",
                wAmount = Captial,
                wShowCreditInfo = ShowAgentCreditInfo ? 'Y' : 'N',
                wShowUpLvlCreditInfo = ShowUpLvlAgentCreditInfo ? 'Y' : 'N',
                wUpdBy = LoginInfo.wUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wRemark = CustomContent ?? ""
            };

            List<GetIOURejectLogResult> _pIOURejectLogData = new List<GetIOURejectLogResult>();
            _pIOURejectLogData.Add(IOURejectData);

            SetIOURejectLogRt _pSetRt = new SetIOURejectLogRt {
                pIOURejectLogListData = _pIOURejectLogData.ToArray(),
                bActionType = 'I',
                bMainCompNo = LoginInfo.wCompNo
            };

            try {
                SetIOURejectLogRp _u = await __repository.SetIOURejectLog(_pSetRt);
                //for testing sp return msg
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, "OK");
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        public override void Run_PreviewCommand() {
            SetIOURejectLog();
            // CreatePopup(typeof(View.Popup.PopUpIOURejectSMSView), "", new ModelBase { bData = data }, true);
            base.Run_PreviewCommand();
        }
        #endregion

    }
}
