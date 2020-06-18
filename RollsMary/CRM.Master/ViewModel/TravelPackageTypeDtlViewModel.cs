using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class TravelPackageTypeDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelPackageTypeDtlViewModel>(TypeKey);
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

        private GetTravelPackageTypeLstResult __oldTravelPackageTypeResult = new GetTravelPackageTypeLstResult { wStatus = 'A' };
        private GetTravelPackageTypeLstResult __travelPackageTypeResult;
        public GetTravelPackageTypeLstResult TravelPackageTypeResult {
            get { return __travelPackageTypeResult ?? (__travelPackageTypeResult = new GetTravelPackageTypeLstResult { wStatus = 'A' }); }
            set { Set(() => TravelPackageTypeResult, ref __travelPackageTypeResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public TravelPackageTypeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TRAVELPACKAGETYPEDTL;
            ModuleTitle = "TRAVELPACKAGETYPEDTL";
            TitleName = Lang.typeTRAVELPACKAGETYPEDTL_Core;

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

            if (ParamIn.bActionType == ActionType.UPDATE) {
                TravelPackageTypeResult = ParamIn.bData as GetTravelPackageTypeLstResult;

                __oldTravelPackageTypeResult = (GetTravelPackageTypeLstResult)RollsMary.Share.Utils.CloneObject(TravelPackageTypeResult);

                UcUpdatedbyVM.IsShow = true;
                UcUpdatedbyVM.wCreateDate = TravelPackageTypeResult.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = TravelPackageTypeResult.wCreatedByCName;
                UcUpdatedbyVM.wUpdDt = TravelPackageTypeResult.wUpdDt;
                UcUpdatedbyVM.wUpdByCName = TravelPackageTypeResult.wUpdByCName;

                this.IsActive = TravelPackageTypeResult.wStatus == 'A';

                if (!this.IsActive) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                }
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { 'P', 'A' }.Contains(TravelPackageTypeResult.wStatus));

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(TravelPackageTypeResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackageType, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(TravelPackageTypeResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackageType, " " + Lang.wName)));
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

                    var _rt = new SetTravelPackageTypeRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp,
                    };
                    _rt.pLst = new[] {
                        new SetTravelPackageTypeResult {
                             RowID = TravelPackageTypeResult.RowID,
                             wCode = TravelPackageTypeResult.wCode,
                             wName = TravelPackageTypeResult.wName,
                             wValidDate = TravelPackageTypeResult.wValidDate,
                             wStatus = TravelPackageTypeResult.wStatus,
                             wUpdBy = pUpdBy,
                             wUpdDt = DateTime.Now,
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetTravelPackageType(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.wTravelPackageType, Lang.Msg_SaveSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackageType, ParamIn.bActionType.ToString(), _rp.msg.Replace("(50001)", "")));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackageType, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTravelPackageTypeDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override async void Run_DelCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetTravelPackageTypeRt {
                        bActionType = 'D',
                        bNonceToken = Guid.NewGuid().ToString(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetTravelPackageTypeResult {
                            RowID = __oldTravelPackageTypeResult.RowID,
                            wStatus = 'T',
                            wUpdDt = DateTime.Now,
                            wUpdBy = pUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetTravelPackageType(_rt, ActionType.DELETE));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.wTravelPackageType, Lang.Msg_SaveSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackageType, ActionType.DELETE, _rp.msg.Replace("(50001)", "")));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackageType, ActionType.DELETE, e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            StatusLst = LookupLst.Get("COMMON_STATUS");
        }

        private bool CompareTravelPackageTypeDtl() {
            if (TravelPackageTypeResult.wName != __oldTravelPackageTypeResult.wName)
                return true;
            else if (TravelPackageTypeResult.wCode != __oldTravelPackageTypeResult.wCode)
                return true;
            else if (TravelPackageTypeResult.wValidDate != __oldTravelPackageTypeResult.wValidDate)
                return true;

            return false;
        }
        #endregion
    }
}
