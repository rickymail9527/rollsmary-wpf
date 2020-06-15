using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {

    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class CasinoCardDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CasinoCardDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository _repository;
        private GetPersonMemberCardResult _oldCasinoCardResultData;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private GetPersonMemberCardResult __casinoCardResultData;
        public GetPersonMemberCardResult CasinoCardResultData {
            get { return __casinoCardResultData; }
            set {
                Set(() => CasinoCardResultData, ref __casinoCardResultData, value);
                RaisePropertyChanged("CasinoCardResultData");
            }
        }

        //private UcUpdatedbyViewModel __ucUpdatedbyVM;
        //public UcUpdatedbyViewModel UcUpdatedbyVM
        //{
        //    get
        //    {
        //        //Load when using control
        //        if (__ucUpdatedbyVM == null)
        //        {
        //            __ucUpdatedbyVM = new UcUpdatedbyViewModel();
        //        }
        //        return __ucUpdatedbyVM;
        //    }
        //}


        public CasinoCardDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONCASINOCARDDTL;
            ModuleTitle = "PERSONCASINOCARDDTL";
            TitleName = Lang.typeCASINOCARDDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            _oldCasinoCardResultData = new GetPersonMemberCardResult();
            CasinoCardResultData = new GetPersonMemberCardResult();
            CasinoCardResultData.wStatus = 'A';
            GetPersonMemberCardResult _personMemberCardResult = ParamIn.bData as GetPersonMemberCardResult;
            if (_personMemberCardResult != null) {
                CasinoCardResultData.wPersonCName = _personMemberCardResult.wPersonCName;
                _oldCasinoCardResultData.wPersonCName = CasinoCardResultData.wPersonCName;
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldCasinoCardResultData = (GetPersonMemberCardResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_personMemberCardResult != null) {
                    CasinoCardResultData.RowID = _personMemberCardResult.RowID;
                    CasinoCardResultData.wPersonRID = _personMemberCardResult.wPersonRID;
                    CasinoCardResultData.wCardType = _personMemberCardResult.wCardType;
                    CasinoCardResultData.wCardNo = _personMemberCardResult.wCardNo;
                    CasinoCardResultData.wRemark = _personMemberCardResult.wRemark;
                    CasinoCardResultData.wExpiryDate = _personMemberCardResult.wExpiryDate;
                    CasinoCardResultData.wStatus = _personMemberCardResult.wStatus;
                    CasinoCardResultData.wUpdBy = _personMemberCardResult.wUpdBy;
                    CasinoCardResultData.wUpdDt = _personMemberCardResult.wUpdDt;
                }
            }

            LoadCasinoData();
            base.Preload();
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(CasinoCardResultData.wPersonCName) || CasinoCardResultData.wPersonCName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonMemberCard, " " + Lang.wPersonRID)));
                return false;
            } else if (string.IsNullOrEmpty(CasinoCardResultData.wCardType) || CasinoCardResultData.wCardType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mPersonMemberCard, " " + Lang.wCardType)));
                return false;
            }

            SetCardDetails();

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                ParamIn.bData = CasinoCardResultData;
                ParamOut = ParamIn;
                Run_CloseCommand(true);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Person Travel", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            //if (!IsDirty) {
            //    IsDirty = CompareCasinoCardDtl();
            //}
            return base.Before_CloseCommand();
        }
        #endregion

        #region private Function
        private bool CompareCasinoCardDtl() {
            if (CasinoCardResultData.wCardNo != _oldCasinoCardResultData.wCardNo)
                return true;
            else if (CasinoCardResultData.wCardType != _oldCasinoCardResultData.wCardType)
                return true;
            else if (CasinoCardResultData.wExpiryDate != _oldCasinoCardResultData.wExpiryDate)
                return true;
            else if (CasinoCardResultData.wPersonCName != _oldCasinoCardResultData.wPersonCName)
                return true;
            else if (CasinoCardResultData.wPersonEName != _oldCasinoCardResultData.wPersonEName)
                return true;
            else if (CasinoCardResultData.wPersonRID != _oldCasinoCardResultData.wPersonRID)
                return true;
            else if (CasinoCardResultData.wRemark != _oldCasinoCardResultData.wRemark)
                return true;
            else if (CasinoCardResultData.wStatus != _oldCasinoCardResultData.wStatus)
                return true;

            return false;
        }
        private void LoadCasinoData() {
            IsBusy = true;
            try {

                StatusLst = LookupLst.Get("COMMON_STATUS");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetCardDetails() {
            if (CasinoCardResultData == null) {
                CasinoCardResultData = new GetPersonMemberCardResult();
            }

            if (string.IsNullOrEmpty(CasinoCardResultData.wCardNo)) {
                CasinoCardResultData.wCardNo = "";
            }
            if (string.IsNullOrEmpty(CasinoCardResultData.wRemark)) {
                CasinoCardResultData.wRemark = "";
            }
            CasinoCardResultData.wCrtBy = base.UpdateUserRid ?? 0;
            CasinoCardResultData.wCrtDt = DateTime.Now;
            if (CasinoCardResultData.wStatus == null || CasinoCardResultData.wStatus == '\0') {
                CasinoCardResultData.wStatus = 'A';
            }
            string[] pWtatueName = StatusLst == null ? null : StatusLst.FirstOrDefault(x => x.Key == CasinoCardResultData.wStatus.ToString()).Title.Split('-');
            CasinoCardResultData.wStatusName = pWtatueName == null && pWtatueName.Length < 1 ? "Active" : pWtatueName[1];//CasinoCardResultData.wStatus == 'A' ? CasinoCardResultData.wStatusName = "Active" : CasinoCardResultData.wStatusName = "Terminate";
            CasinoCardResultData.wUpdBy = base.UpdateUserRid ?? 0;
            CasinoCardResultData.wUpdDt = DateTime.Now;
        }

        #endregion

        //private async void LoadPerson() {
        //    ObservableCollection<Option> personRelationShipsPersons = new ObservableCollection<Option>();
        //    //string test = "";
        //    var temp = new GetPersonRt {
        //        pwAgentCodeIn = null,
        //        pwCName = null,
        //        pwRole = null,
        //        pwStatus = null,
        //        pwLangCd = LoginInfo.wUsrSysLang
        //    };

        //    GetPersonRp RelatedClientpersonLst = await __shareRepository.GetPersonAsync(temp);

        //    if (RelatedClientpersonLst.msg.Equals("OK") && RelatedClientpersonLst.wRecordCount > 0) {
        //        foreach (GetPersonResult result in RelatedClientpersonLst.wLst)
        //            personRelationShipsPersons.Add(new Option { Title = result.wCName, Key = result.RowID.ToString() });
        //    }
        //    RelatedClientName = personRelationShipsPersons;
        //}
    }

}
