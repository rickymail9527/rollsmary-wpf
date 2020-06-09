using CRM.Master.MasterService;
using CRM.Master.Service;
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
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class SpaSettingsDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpaSettingsDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetSpaLstResult __oldSpaResult = new GetSpaLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetSpaLstResult __spaResult;
        public GetSpaLstResult SpaResult {
            get { return __spaResult ?? (__spaResult = new GetSpaLstResult { wStatus = 'A', wSeqNo = 1, wWorkHours = DateTime.Now.ToString() }); }
            set { Set(() => SpaResult, ref __spaResult, value); }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return _statusLst; }
            set { Set(() => StatusLst, ref _statusLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                SpaResult.wHotelRid = (value?.Key).TryParse<long>();
            }
        }

        private string __telephone = string.Empty;
        public string Telephone {
            get { return __telephone; }
            set {
                string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                if (string.IsNullOrWhiteSpace(value) || (Regex.IsMatch(value, _pattern) && value.Count(ch => ch == '+') == 1)) {
                    Set(() => Telephone, ref __telephone, value);
                } else if (Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => Telephone, ref __telephone, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => Telephone, ref __telephone, string.Empty);
                }
            }
        }

        private int? __sequenceNo = 1;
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
        public SpaSettingsDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SPADTL;
            ModuleTitle = "SPADTL";
            TitleName = Lang.typeSPA_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                var _lst = ParamIn.bData as ObservableCollection<GetSpaLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                SpaResult.wSeqNo = SequenceNo.Value;
                __oldSpaResult.wSeqNo = SequenceNo.Value;
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldSpaResult = ParamIn.bData as GetSpaLstResult;

                if (__oldSpaResult != null) {
                    SpaResult.RowID = __oldSpaResult.RowID;
                    SpaResult.wName = __oldSpaResult.wName;
                    SpaResult.wPhone = __oldSpaResult.wPhone;
                    SpaResult.wHotelRid = __oldSpaResult.wHotelRid;
                    SpaResult.wAddress = __oldSpaResult.wAddress;
                    SpaResult.wWorkHours = __oldSpaResult.wWorkHours;
                    SpaResult.wRemark = __oldSpaResult.wRemark;
                    SpaResult.wSeqNo = __oldSpaResult.wSeqNo;
                    SpaResult.wStatus = __oldSpaResult.wStatus;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldSpaResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldSpaResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldSpaResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldSpaResult.wUpdByCName;

                    Telephone = __oldSpaResult.wPhone;
                    SequenceNo = __oldSpaResult.wSeqNo;

                    SelectedHotel = HotelLst?.FirstOrDefault(item => item.Key == SpaResult.wHotelRid?.ToString());

                    this.IsActive = __oldSpaResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            this.IsBusy = false;

            base.Preload();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //酒店
            if (SelectedHotel == null && !string.IsNullOrWhiteSpace(HotelName)) {
                SelectedHotel = HotelLst.FirstOrDefault(item => item.Title == HotelName);
                if (SelectedHotel == null) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotel)));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(SpaResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSpa, " " + Lang.wSpaName)));
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(SpaResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSpa, " " + Lang.wStatus)));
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

                    var _rt = new SetSpaRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetSpaResult {
                             RowID = SpaResult.RowID,
                             wName = SpaResult.wName,
                             wPhone = Telephone,
                             wHotelRid = SpaResult.wHotelRid,
                             wAddress = SpaResult.wAddress.IsNull(string.Empty),
                             wWorkHours = SpaResult.wWorkHours.IsNull(string.Empty),
                             wRemark = SpaResult.wRemark.IsNull(string.Empty),
                             wSeqNo = SequenceNo.GetValueOrDefault(),
                             wStatus = SpaResult.wStatus,
                             wUpdBy = pUpdBy
                        }
                    };

                    var rp = await Task.Run(() => __repository.SetSpa(_rt, ParamIn.bActionType));
                    if (rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Spa", ParamIn.bActionType.ToString(), rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Spa", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareSpaSetting();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _hotelLst = this.LoadHotelLst(),
                        () => _statusLst = this.LoadStatusLst()
                    );
                });

                HotelLst = _hotelLst;
                StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSPADTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadStatusLst() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(CRMStatusOptionLst.Options.Select(result => new Option { Title = result.Title, Key = result.Key.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadHotelLst() {
            var _rt = new GetHotelLstRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelLst(_rt);
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }).OrderBy(item => item.Title));

            return _lst;
        }

        private bool CompareSpaSetting() {
            if (SpaResult.wAddress != __oldSpaResult.wAddress)
                return true;
            else if (SpaResult.wWorkHours != __oldSpaResult.wWorkHours)
                return true;
            else if (SpaResult.wHotelRid.GetValueOrDefault() != __oldSpaResult.wHotelRid.GetValueOrDefault())
                return true;
            else if (SpaResult.wName != __oldSpaResult.wName)
                return true;
            else if (SpaResult.wRemark != __oldSpaResult.wRemark)
                return true;
            else if (SpaResult.wStatus != __oldSpaResult.wStatus)
                return true;
            else if (Telephone != __oldSpaResult.wPhoneNo)
                return true;

            return false;
        }
        #endregion
    }

}
