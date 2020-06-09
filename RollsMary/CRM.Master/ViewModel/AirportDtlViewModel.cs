using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class AirportDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AirportDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetAirportLstResult __oldAirportResult = new GetAirportLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetAirportLstResult __airportResult;
        public GetAirportLstResult AirportResult {
            get { return __airportResult ?? (__airportResult = new GetAirportLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => AirportResult, ref __airportResult, value); }
        }

        private ObservableCollection<Option> __cityLst;
        public ObservableCollection<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedCity;
        public Option SelectedCity {
            get { return __selectedCity; }
            set {
                Set(() => SelectedCity, ref __selectedCity, value);
                AirportResult.wCity = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __cityName;
        public string CityName {
            get { return __cityName; }
            set { Set(() => CityName, ref __cityName, value); }
        }

        private int? __sequenceNo;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public AirportDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AIRPORTDTL;
            ModuleTitle = "AIRPORTDTL";
            TitleName = Lang.typeAIRPORTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetAirportLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                AirportResult.wSeqNo = SequenceNo.Value;
                __oldAirportResult.wSeqNo = SequenceNo.Value;

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldAirportResult = ParamIn.bData as GetAirportLstResult;

                if (__oldAirportResult != null) {
                    AirportResult.RowID = __oldAirportResult.RowID;
                    AirportResult.wCName = __oldAirportResult.wCName;
                    AirportResult.wEName = __oldAirportResult.wEName;
                    AirportResult.wCode = __oldAirportResult.wCode;
                    AirportResult.wCity = __oldAirportResult.wCity;
                    AirportResult.wRemark = __oldAirportResult.wRemark;
                    AirportResult.wStatus = __oldAirportResult.wStatus;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldAirportResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldAirportResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldAirportResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldAirportResult.wUpdByCName;

                    SequenceNo = __oldAirportResult.wSeqNo;

                    SelectedCity = CityLst?.FirstOrDefault(item => item.Key == AirportResult.wCity);

                    this.IsActive = __oldAirportResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //城市
            if (SelectedCity == null && !string.IsNullOrWhiteSpace(CityName)) {
                SelectedCity = CityLst.FirstOrDefault(item => item.Title == CityName);
                if (SelectedCity == null) {
                    CityName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wCity));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(AirportResult.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCName));
                return false;
            } else if (string.IsNullOrWhiteSpace(AirportResult.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEName));
                return false;
            } else if (string.IsNullOrWhiteSpace(AirportResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCode));
                return false;
            } else if (string.IsNullOrWhiteSpace(AirportResult.wCity)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCity));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(AirportResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
                return false;
            } else if (SequenceNo.GetValueOrDefault() <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wSeqNo));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetAirportRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp,
                    };
                    _rt.pLst = new[] {
                        new SetAirportResult {
                            RowID = AirportResult.RowID,
                            wCName = AirportResult.wCName,
                            wEName = AirportResult.wEName,
                            wCode = AirportResult.wCode,
                            wCity = AirportResult.wCity,
                            wRemark = AirportResult.wRemark.IsNull(string.Empty),
                            wSeqNo = SequenceNo.Value,
                            wStatus = AirportResult.wStatus,
                            wUpdBy = pUpdBy,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetAirport(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        //机场更新 static AirportList 要重新Load 更新 AirportList
                        AirportLst.Cleanup();

                        ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", "Airport ", ParamIn.bActionType.ToString(), Lang.Msg_SaveSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Airport ", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Airport ", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareAirportDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            CityLst = Helper.Utils.GetLookupList("CITY");
            StatusLst = new ObservableCollection<Option>(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key }));
        }

        private bool CompareAirportDtl() {
            if (__oldAirportResult.wCity != AirportResult.wCity)
                return true;
            else if (__oldAirportResult.wCode != AirportResult.wCode)
                return true;
            else if (__oldAirportResult.wCName != AirportResult.wCName)
                return true;
            else if (__oldAirportResult.wEName != AirportResult.wEName)
                return true;
            else if (__oldAirportResult.wRemark != AirportResult.wRemark)
                return true;
            else if (__oldAirportResult.wSeqNo != SequenceNo)
                return true;
            else if (__oldAirportResult.wStatus != AirportResult.wStatus)
                return true;

            return false;
        }
        #endregion
    }
}
