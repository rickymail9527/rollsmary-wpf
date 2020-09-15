using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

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
            set { Set(() => CiscoActionHistoryDtlResult, ref _CiscoActionHistoryDtlResult, value); }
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

        private int _RecordCount;
        public int RecordCount {
            get { return _RecordCount; }
            set { Set(() => RecordCount, ref _RecordCount, value); }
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
                GetCiscoActionHistoryDtl_EnquiryRp _rp =
                         await _repository.GetCiscoActionHistoryDtl_EnquiryAsync(new GetCiscoActionHistoryDtl_EnquiryRt() {
                             pGuid = Guid
                         });
                RecordCount = 0;
                if (_rp.msg == "OK") {
                    RecordCount = _rp.wRecordCount.Value;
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



    }
}
