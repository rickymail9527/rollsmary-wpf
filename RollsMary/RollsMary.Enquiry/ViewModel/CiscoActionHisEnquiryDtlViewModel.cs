using GalaSoft.MvvmLight.Command;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Enquiry.ViewModel {
    public class CiscoActionHisEnquiryDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CiscoActionHisEnquiryDtlViewModel>(TypeKey);
        }

        #region private properties
        private IEnquiryRepository _repository;
        #endregion private properties

        #region Constructor
        public CiscoActionHisEnquiryDtlViewModel(IEnquiryRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CISCOACTIONHISENQUIRYDTL;
            TitleName = Lang.typeCISCOACTIONHISENQUIRYDTL_Core;
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        private ObservableCollection<GetCiscoActionHistoryDtl_EnquiryResult> _CiscoActionHistoryDtlResult;
        public ObservableCollection<GetCiscoActionHistoryDtl_EnquiryResult> CiscoActionHistoryDtlResult {
            get { return _CiscoActionHistoryDtlResult; }
            set { Set(() => CiscoActionHistoryDtlResult, ref _CiscoActionHistoryDtlResult, value);
                RaisePropertyChanged("CiscoActionHistoryDtlResult_Tel");
                RaisePropertyChanged("CiscoActionHistoryDtlResult_IPAD3BO");
                RaisePropertyChanged("CiscoActionHistoryDtlResult_Apps");
                RaisePropertyChanged("RecordCount_Tel");
                RaisePropertyChanged("RecordCount_IPAD3BO");
                RaisePropertyChanged("RecordCount_Apps");
            }
        }

        public List<GetCiscoActionHistoryDtl_EnquiryResult> CiscoActionHistoryDtlResult_Tel {
            get {
                if (_CiscoActionHistoryDtlResult != null) {
                    return _CiscoActionHistoryDtlResult.Where(q => q.wDevice == "TEL").ToList();
                } else {
                    return new List<GetCiscoActionHistoryDtl_EnquiryResult>();
                }
                
            }
        }

        public List<GetCiscoActionHistoryDtl_EnquiryResult> CiscoActionHistoryDtlResult_IPAD3BO {
            get {
                if (_CiscoActionHistoryDtlResult != null) {
                    return _CiscoActionHistoryDtlResult.Where(q => q.wDevice == "IPAD3BO").ToList();
                } else {
                    return new List<GetCiscoActionHistoryDtl_EnquiryResult>();
                }
            }
        }

        public List<GetCiscoActionHistoryDtl_EnquiryResult> CiscoActionHistoryDtlResult_Apps {
            get { 
                if (_CiscoActionHistoryDtlResult != null) {
                    return _CiscoActionHistoryDtlResult.Where(q => q.wDevice == "SUN").ToList();
                } else {
                    return new List<GetCiscoActionHistoryDtl_EnquiryResult>();
                }
            }
        }

        private GetCiscoActionHistoryDtl_EnquiryResult _CiscoActionHistoryDtl;
        public GetCiscoActionHistoryDtl_EnquiryResult CiscoActionHistoryDtl {
            get { return _CiscoActionHistoryDtl; }
            set {
                Set(() => CiscoActionHistoryDtl, ref _CiscoActionHistoryDtl, value);
                if (value != null && value.wType == "IVR_VERIFY_TO_PLAY_ACTION") {
                    LoadIVRActionVerify(value.wKey, value.RowID);
                    ShowIVRActionVerifyFocus = true;
                } else {
                    ShowIVRActionVerifyFocus = false;
                }
            }
        }

        private ObservableCollection<GetIVRActionVerifyRequestDtl_EnquiryResult> _IVRActionVerifyResult;
        public ObservableCollection<GetIVRActionVerifyRequestDtl_EnquiryResult> IVRActionVerifyResult {
            get { return _IVRActionVerifyResult; }
            set { Set(() => IVRActionVerifyResult, ref _IVRActionVerifyResult, value); }
        }

        private bool _ShowIVRActionVerify = false;
        public bool ShowIVRActionVerify {
            get { return _ShowIVRActionVerify; }
            set { Set(() => ShowIVRActionVerify, ref _ShowIVRActionVerify, value); }
        }

        private bool _ShowIVRActionVerifyFocus;
        public bool ShowIVRActionVerifyFocus {
            get { return _ShowIVRActionVerifyFocus; }
            set { Set(() => ShowIVRActionVerifyFocus, ref _ShowIVRActionVerifyFocus, value); }
        }

        private string _Guid;
        public string Guid {
            get { return _Guid; }
            set { Set(() => Guid, ref _Guid, value); }
        }

        private bool _IsTelMask = true;
        public bool IsTelMask {
            get { return _IsTelMask; }
            set { Set(() => IsTelMask, ref _IsTelMask, value); }
        }
        private bool _IsTelMask_3BO = true;
        public bool IsTelMask_3BO {
            get { return _IsTelMask_3BO; }
            set { Set(() => IsTelMask_3BO, ref _IsTelMask_3BO, value); }
        }
        private bool _IsTelMask_Apps = true;
        public bool IsTelMask_Apps {
            get { return _IsTelMask_Apps; }
            set { Set(() => IsTelMask_Apps, ref _IsTelMask_Apps, value); }
        }

        public int RecordCount_Tel {
            get { return CiscoActionHistoryDtlResult_Tel != null ? CiscoActionHistoryDtlResult_Tel.Count() : 0; }
        }

        public int RecordCount_IPAD3BO {
            get { return CiscoActionHistoryDtlResult_IPAD3BO != null ? CiscoActionHistoryDtlResult_IPAD3BO.Count() : 0; }
        }
        
        public int RecordCount_Apps {
            get { return CiscoActionHistoryDtlResult_Apps != null ? CiscoActionHistoryDtlResult_Apps.Count() : 0; }
        }


        private string _ShowDTMFInput;
        public string ShowDTMFInput {
            get { return _ShowDTMFInput; }
            set { Set(() => ShowDTMFInput, ref _ShowDTMFInput, value); }
        }

        private string __ColDTMFInputHeader;
        public string ColDTMFInputHeader {
            get { return __ColDTMFInputHeader; }
            set { Set(() => ColDTMFInputHeader, ref __ColDTMFInputHeader, value); }
        }


        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Preload() {
            LoadData();

            base.Preload();
        }

        private async void LoadData() {
            try {
                ShowDTMFInput = "0";
                ColDTMFInputHeader = "";
                if (new string[] { "Administrator", "IT NETWORK TEAM" }.Contains(LoginInfo.wRoleCd)) {
                    ShowDTMFInput = "Auto";
                    ColDTMFInputHeader = Lang.wDTMFInput;
                }
                IsBusy = true;
                Guid = ((GetCiscoActionHistory_EnquiryResult)ParamIn.bData).wRequest_Guid;
                __PageAgentCodeIn = ((GetCiscoActionHistory_EnquiryResult)ParamIn.bData).wAgentCodeIn;

                GetCiscoActionHistoryDtl_EnquiryRp _rp =
                         await _repository.GetCiscoActionHistoryDtl_EnquiryAsync(new GetCiscoActionHistoryDtl_EnquiryRt() {
                             pGuid = Guid
                         });
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Where(w => w.wType == "IVR_VERIFY_TO_PLAY_ACTION").Count() == 0) {
                        ShowIVRActionVerify = false;
                    } else {
                        ShowIVRActionVerify = true;
                    }
                    if (_rp.wRecordCount > 0) {
                        CiscoActionHistoryDtlResult = new ObservableCollection<GetCiscoActionHistoryDtl_EnquiryResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadIVRActionVerify(string guid, long pRowID) {
            try {
                IsBusy2 = true;
                GetIVRActionVerifyRequestDtl_EnquiryRp _rp = await _repository.GetIVRActionVerifyRequestDtl_EnquiryAsync(new GetIVRActionVerifyRequestDtl_EnquiryRt() { pGuid = guid, pRowID = pRowID });
                if (_rp.msg == "OK") {

                    IVRActionVerifyResult = new ObservableCollection<GetIVRActionVerifyRequestDtl_EnquiryResult>(_rp.wLst);

                } else {
                    IVRActionVerifyResult = new ObservableCollection<GetIVRActionVerifyRequestDtl_EnquiryResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy2 = false;
            }
        }

        private ICommand _ShowTelCommand;
        public ICommand ShowTelCommand {
            get {
                if (_ShowTelCommand == null) {
                    _ShowTelCommand = new RelayCommand<object>((param) => OnShowTel());
                }
                return _ShowTelCommand;
            }
        }

        private ICommand _Show3BOTelCommand;
        public ICommand Show3BOTelCommand {
            get {
                if (_Show3BOTelCommand == null) {
                    _Show3BOTelCommand = new RelayCommand<object>((param) => OnShow3BOTel());
                }
                return _Show3BOTelCommand;
            }
        }

        private ICommand _ShowAppsTelCommand;
        public ICommand ShowAppsTelCommand {
            get {
                if (_ShowAppsTelCommand == null) {
                    _ShowAppsTelCommand = new RelayCommand<object>((param) => OnShowAppsTel());
                }
                return _ShowAppsTelCommand;
            }
        }

        private void OnShowTel() {

            SearchStr = "電話記錄查詢 - 電話號碼 - GUID : " + Guid;
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { bType = "TEL" });
            SearchStr = "";
            
        }
        private void OnShow3BOTel() {

            SearchStr = "電話記錄查詢 - 電話號碼 - 3BO - GUID : " + Guid;
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { bType = "3BO" });
            SearchStr = "";

        }
        private void OnShowAppsTel() {

            SearchStr = "電話記錄查詢 - 電話號碼 - APPS - GUID : " + Guid;
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { bType = "APPS" });
            SearchStr = "";

        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET") {

                switch (pParam.bType) {
                    case "TEL":
                        IsTelMask = false;
                        break;
                    case "3BO":
                        IsTelMask_3BO = false;
                        break;
                    case "APPS":
                        IsTelMask_Apps = false;
                        break;

                    default:
                        break;
                }
                
            } 
        }

    }
}
