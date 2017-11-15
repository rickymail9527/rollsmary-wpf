using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;

namespace RollsMary.Others.ViewModel {
    public class LIMOBookingViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcAgentCodeVM != null) {
                UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                UcAgentCodeVM.Cleanup();
            }

            if (UcAgentAuthVM != null) {
                UcAgentAuthVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LIMOBookingViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository = new OthersRepository();
        private long _requestID = 0;

        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.LIMOBOOKING;
            ModuleTitle = "LIMOBOOKING";
            SetDtlTitleName(Lang.typeLIMOBOOKING_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {

            New_Booking(ParamIn.bAgentCodeIn);

            base.Preload();
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        private SetLIMOBookingRt _SetLIMOBookingRt;
        public SetLIMOBookingRt SetLIMOBookingRt {
            get {
                return this._SetLIMOBookingRt;
            }
            set {
                Set(() => SetLIMOBookingRt, ref _SetLIMOBookingRt, value);
            }
        }

        public override bool Before_SaveCommand() {

            return Validation() && base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SetLIMOBooking();
            base.Run_SaveCommand();
        }

        #region function
        private bool Validation() {
            return DoValidation(new Dictionary<string, bool>() {
                    {string.Format(Lang.global_msgInfoFieldInputMissing,UcAgentCodeVM.wAgentCodeText), UcAgentCodeVM.wAgentCodeIn==null},
                    {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAuthoize),string.IsNullOrEmpty(UcAgentAuthVM.wAuthCName)},
                    {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wPhoneDist),SetLIMOBookingRt.pDist == null },
                    {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.txtPhone),String.IsNullOrEmpty(SetLIMOBookingRt.pPhone)  },
                    {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.txtStaffName),String.IsNullOrEmpty(SetLIMOBookingRt.pRequestStaffName)  },
                    {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.global_txtDept),String.IsNullOrEmpty(SetLIMOBookingRt.pRequestStaffDept)  },
                    {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wDateTime), UcDateVM.wDateTime == null  },
                });
        }

        private void New_Booking(string pAgentCodeIn = "") {
            _requestID = GenRequestID();

            UcAgentCodeVM.wAgentCodeIn = string.IsNullOrEmpty(pAgentCodeIn) ? null : pAgentCodeIn;
            UcAgentAuthVM.wAgentCodeIn = string.IsNullOrEmpty(pAgentCodeIn) ? null : pAgentCodeIn;

            SetLIMOBookingRt = new SetLIMOBookingRt {
                pRequestId = _requestID,
                pDomainCd = string.Empty,
                pAgentId = string.Empty,
                pCustId = string.Empty,
                pCustName = string.Empty,
                pDist = null,
                pPhone = string.Empty,
                pRequestStaffName = LoginInfo.wUserId,
                pRequestStaffDept = LoginInfo.wDept,
                pRequestStaffDist = null,
                pRequestStaffPhone = string.Empty,
                pServiceDate = DateTime.Now,
                pRoutes = string.Empty,
                pRemarks = string.Empty,
            };
        }

        public void SetLIMOBooking() {
            try {

                SetLIMOBookingRt _rt = new SetLIMOBookingRt {
                    pRequestId = _requestID,
                    pDomainCd = DomainCd,
                    pAgentId = UcAgentCodeVM.wAgentCodeIn,
                    pAgentName = UcAgentCodeVM.wAgentCName,
                    pCustId = UcAgentAuthVM.wAuthAgentCodeIn,
                    pCustName = UcAgentAuthVM.wAuthCName,
                    pDist = SetLIMOBookingRt.pDist,
                    pPhone = SetLIMOBookingRt.pPhone,
                    pRequestStaffName = SetLIMOBookingRt.pRequestStaffName,
                    pRequestStaffDept = SetLIMOBookingRt.pRequestStaffDept,
                    pRequestStaffDist = SetLIMOBookingRt.pRequestStaffDist,
                    pRequestStaffPhone = SetLIMOBookingRt.pRequestStaffPhone,
                    pServiceDate = UcDateVM.wDateTime ?? DateTime.UtcNow.AddHours(8),
                    pRoutes = SetLIMOBookingRt.pRoutes,
                    pRemarks = SetLIMOBookingRt.pRemarks,
                };

                SetLIMOBookingRp _u = _repository.SetLIMOBooking(_rt);
                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.txtSetLIMOSuccess);
                    New_Booking();
                    Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, string.Format(Lang.txtSetLIMOFail, _u.msg));
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private string DomainCd {
            get {
                if (LoginInfo.wCompLocationGrp.Contains("mac"))
                    return "MACAU";
                else if (LoginInfo.wCompLocationGrp.Contains("kor"))
                    return "KOREA";
                else if (LoginInfo.wCompLocationGrp.Contains("viet"))
                    return "VIETNAM";
                else if (LoginInfo.wCompLocationGrp.Contains("aust"))
                    return "AUSTRALIA";
                else if (LoginInfo.wCompLocationGrp.Contains("philip"))
                    return "PHILIPPINES";
                return string.Empty;
            }
        }
        #endregion

        #region UC
        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private UcAgentAuthViewModel __UcAgentAuthVM;
        public UcAgentAuthViewModel UcAgentAuthVM {
            get {
                if (__UcAgentAuthVM == null) {
                    __UcAgentAuthVM = new UcAgentAuthViewModel();
                    __UcAgentAuthVM.PropertyChanged += __UcAgentAuthVM_PropertyChanged;
                }
                return __UcAgentAuthVM;
            }
        }

        private void __UcAgentAuthVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                if (SetLIMOBookingRt != null && UcAgentAuthVM.AuthDataFullLst != null) {
                    switch (e.PropertyName) {
                        case "wAuthAgentCodeIn":
                            if (UcAgentAuthVM.wAuthAgentCodeIn != null) {
                                SetLIMOBookingRt.pDist = null;
                                SetLIMOBookingRt.pPhone = string.Empty;
                                GetUsrSMSTel_ByAgentCodeInRp _u = _repository.GetUsrSMSTel_ByAgentCodeIn(new GetUsrSMSTel_ByAgentCodeInRt { pAgentCodeIn = UcAgentAuthVM.wAuthAgentCodeIn.ToString() });

                                if (_u.wRecordCount > 0) {
                                    GetUsrSMSTel_ByAgentCodeInResult result = _u.wLst.Where(x => x.wSMSGrp.Equals("TEL_GRP_TEL") || x.wSMSGrp.Equals("TEL_GRP_OTHERS")).OrderByDescending(x => x.wSMSGrp).ThenBy(x => x.wSeq).FirstOrDefault();
                                    int _wDialCode;

                                    if (result != null) {
                                        int.TryParse(result.wDialCode, out _wDialCode);

                                        SetLIMOBookingRt.pDist = _wDialCode;
                                        SetLIMOBookingRt.pPhone = result.wTel;
                                    } else {
                                        SetLIMOBookingRt.pDist = null;
                                        SetLIMOBookingRt.pPhone = "";
                                    }
                                }
                            }
                            break;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (SetLIMOBookingRt != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wAgentCodeIn":
                        SetLIMOBookingRt.pAgentId = UcAgentCodeVM.wAgentCodeIn;

                        UcAgentAuthVM.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;

                        break;
                    default:
                        break;
                }
            }
        }

        private UcDateViewModel __UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = true;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = false;
                    __UcDateVM.IsShowTime = true;
                    __UcDateVM.IsShowDateText = false;
                    __UcDateVM.wDate = DateTime.Now;
                    __UcDateVM.wTime = DateTime.Now;
                }
                return __UcDateVM;
            }
        }


        #endregion

    }
}
