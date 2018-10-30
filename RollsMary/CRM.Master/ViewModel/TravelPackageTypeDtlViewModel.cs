using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Master.ViewModel {
    class TravelPackageTypeDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelPackageTypeDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Constructor
        public TravelPackageTypeDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            TravelPackageTypeResultData = new GetTravelPackageTypeResult();
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private GetTravelPackageTypeResult __travelPackageTypeResultData;
        private List<Option> __statusLst;
        private GetTravelPackageTypeResult _oldTravelPackageTypeResultData;
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        #endregion

        #region Public Properties

        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        public GetTravelPackageTypeResult TravelPackageTypeResultData {
            get { return __travelPackageTypeResultData; }
            set {
                Set(() => TravelPackageTypeResultData, ref __travelPackageTypeResultData, value);
                RaisePropertyChanged("TravelPackageTypeResultData");
            }
        }

        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRAVELPACKAGETYPEDTL;
            ModuleTitle = "TRAVELPACKAGETYPEDTL";
            TitleName = Lang.typeTRAVELPACKAGETYPEDTL_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);

            _oldTravelPackageTypeResultData = new GetTravelPackageTypeResult();
            LoadDropDownData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                TravelPackageTypeResultData = new GetTravelPackageTypeResult();
                TravelPackageTypeResultData = (ParamIn.bData as GetTravelPackageTypeResult);
                _oldTravelPackageTypeResultData = (GetTravelPackageTypeResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                UcUpdatedbyVM.wUpdByCName = TravelPackageTypeResultData.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = TravelPackageTypeResultData.wUpdDt;
                UcUpdatedbyVM.wCreateDate = TravelPackageTypeResultData.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = TravelPackageTypeResultData.wCreatedByCName;
                UcUpdatedbyVM.IsShow = true;
                if (TravelPackageTypeResultData.wStatus.Equals('T')) {
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                TravelPackageTypeResultData.wStatus = 'A';
                UcUpdatedbyVM.IsShow = false;
                _oldTravelPackageTypeResultData.wStatus = 'A';
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(TravelPackageTypeResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(TravelPackageTypeResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }


        #endregion

        #region Private Function
        private void LoadDropDownData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS").ToList();
        }
        #endregion

        #region Command

        #region Save command
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(TravelPackageTypeResultData.wCode) || TravelPackageTypeResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackageType, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(TravelPackageTypeResultData.wName) || TravelPackageTypeResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackageType, " " + Lang.wName)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetTravelPackageTypeResult> list = new List<SetTravelPackageTypeResult>();
                list.Add(
                     new SetTravelPackageTypeResult {
                         RowID = TravelPackageTypeResultData.RowID,
                         wCode = TravelPackageTypeResultData.wCode,
                         wName = string.IsNullOrWhiteSpace(TravelPackageTypeResultData.wName) ? string.Empty : TravelPackageTypeResultData.wName,
                         wValidDate = TravelPackageTypeResultData.wValidDate,
                         wStatus = TravelPackageTypeResultData.wStatus,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         wCrtDt = DateTime.Now,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetTravelPackageTypeRt rt = new SetTravelPackageTypeRt();
                SetTravelPackageTypeRp rp = new SetTravelPackageTypeRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = __repository.SetTravelPackageType(rt, ParamIn.bActionType);
                if (!rp.msg.Equals("OK") || rp.msg.Contains("50001")) {
                    string _msg = rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackageType, ParamIn.bActionType.ToString(), _msg));
                } else {
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.wTravelPackageType, Lang.Msg_SaveSuccess));
                    Run_CloseCommand();

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackageType, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                TravelPackageTypeResultData = new GetTravelPackageTypeResult();
                LoadDropDownData();
            }
            base.Run_ResetCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareEventCodeDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetTravelPackageTypeResult result = _oldTravelPackageTypeResultData;
                List<SetTravelPackageTypeResult> list = new List<SetTravelPackageTypeResult>();
                list.Add(
                    new SetTravelPackageTypeResult {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wValidDate = result.wValidDate,
                        wStatus = result.wStatus,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetTravelPackageTypeRt rt = new SetTravelPackageTypeRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetTravelPackageType(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion
        #endregion

        #region PrivateMethods
        private bool CompareEventCodeDtl() {

            if (TravelPackageTypeResultData.wName != _oldTravelPackageTypeResultData.wName)
                return true;
            else if (TravelPackageTypeResultData.wCode != _oldTravelPackageTypeResultData.wCode)
                return true;
            else if (TravelPackageTypeResultData.wValidDate != _oldTravelPackageTypeResultData.wValidDate)
                return true;

            return false;
        }
        #endregion
    }
}
