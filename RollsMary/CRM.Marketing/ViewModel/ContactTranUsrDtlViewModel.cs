using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace CRM.Marketing.ViewModel {
    public class ContactTranUsrDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (_UcUserVM != null) {
                _UcUserVM.PropertyChanged -= _UcUserVM_PropertyChanged;
                _UcUserVM.Cleanup();
            }
            _UcUserVM = null;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ContactTranUsrDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMarketingRepository __repository;
        #endregion

        #region Constructor
        public ContactTranUsrDtlViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region option list
        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref __DepartmentLst, value);
            }
        }
        #endregion

        #region UC
        private RollsMary.Base.ViewModel.UserControls.UcUserViewModel _UcUserVM;
        public RollsMary.Base.ViewModel.UserControls.UcUserViewModel UcUserVM {
            get {
                //Load when using control
                if (_UcUserVM == null) {
                    _UcUserVM = new RollsMary.Base.ViewModel.UserControls.UcUserViewModel();
                    _UcUserVM.PropertyChanged += _UcUserVM_PropertyChanged;
                }
                return _UcUserVM;
            }
        }



        #endregion

        #region data
        private GetContactTranUsrResult __ContactTranUsrResultData = new GetContactTranUsrResult();
        public GetContactTranUsrResult ContactTranUsrResultData {
            get { return __ContactTranUsrResultData; }
            set {
                Set(() => ContactTranUsrResultData, ref __ContactTranUsrResultData, value);
            }
        }

        #endregion

        #region override functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_CONTACTTRANUSRDTL;
            ModuleTitle = "CRM_CONTACTTRANUSRDTL";
            TitleName = Lang.typeCRM_CONTACTTRANUSRDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            //Default value
            //ContactTranUsrResultData.wCompNo = LoginInfo.wCompNo;
            //ContactTranUsrResultData.wDeptCd = LoginInfo.wDept;
            //ContactTranUsrResultData.wDate = DateTime.UtcNow.AddHours(8);

            //Load data
            //LoadCompany();
            LoadDepartment();
            //LoadTaskType();
            //LoadStatus();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                LoadContactTranUsr(ParamIn.bRowID);

            }

            base.Preload();
        }



        public override bool Before_SaveCommand() {
            //if (ContactTranUsrResultData.wCompNo <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCRMPlace)));
            //    return false;
            //} else if (string.IsNullOrWhiteSpace(ContactTranUsrResultData.wDeptCd)) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDept)));
            //    return false;
            //} else if (TaskSheetResultData.wDate == null) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDateOption)));
            //    return false;
            //}
            SetContactTranUsr();
            if (ContactTranUsrResultData.wUsrRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStaff)));
                return false;
            } else if (string.IsNullOrEmpty(ContactTranUsrResultData.wDeptCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDept)));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion

        #region load data

        private async void LoadContactTranUsr(long pRowID) {
            try {

                GetContactTranUsrRt _rt = new GetContactTranUsrRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetContactTranUsrRp _u = await __repository.GetContactTranUsrAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u != null) {
                        ContactTranUsrResultData = _u.wLst;
                        UcUserVM.SetUsrData(ContactTranUsrResultData.wUsrRid);

                    } else {
                        if (ContactTranUsrResultData != null)
                            ContactTranUsrResultData = null;

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        private void LoadDepartment() {
            //IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        #endregion

        #region Private functions
        private bool SaveResults() {
            try {

                ContactTranUsrResultData.wUpdBy = base.UpdateUserRid ?? 0;
                ContactTranUsrResultData.wUpdDt = DateTime.UtcNow.AddHours(8);

                if (ParamIn.bActionType == ActionType.INSERT) {
                    ContactTranUsrResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    ContactTranUsrResultData.wCrtDt = DateTime.UtcNow.AddHours(8);
                    ContactTranUsrResultData.wContactTranRid = ParamIn.bRowID;
                }


                SetContactTranUsrRt _rt = new SetContactTranUsrRt();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;
                GetContactTranUsrResult[] _lst = new GetContactTranUsrResult[1];

                _lst[0] = ContactTranUsrResultData;
                _rt.wLst = _lst;
                _rt.bActionType = Utils.ParseActionType(ParamIn.bActionType);
                SetContactTranUsrRp _rp = __repository.SetContactTranUsr(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ContactTranUsrResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        if (ParamIn.bActionType == ActionType.INSERT)
                            LoadContactTranUsr(_rp.wLst.FirstOrDefault().RowID);

                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        private void SetContactTranUsr() {
            if (ContactTranUsrResultData == null) {
                ContactTranUsrResultData = new GetContactTranUsrResult();
            }

            if (ContactTranUsrResultData.wStatus == default(char)) {
                ContactTranUsrResultData.wStatus = 'A';
            }

        }

        private void _UcUserVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wUsrRid") {
                if (ContactTranUsrResultData != null) {
                    ContactTranUsrResultData.wUsrRid = _UcUserVM.wUsrRid ?? 0;
                }
            }
            if (e.PropertyName == "wDeptCd") {
                if (DepartmentLst != null) {
                    var _q = DepartmentLst.Where(q => q.Key == _UcUserVM.wDeptCd);
                    if (_q.Any()) {
                        ContactTranUsrResultData.wDeptCd = _UcUserVM.wDeptCd;
                    }
                }
            }
        }
        #endregion
    }
}
