using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerInsuranceAddCapitalViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm


            base.Cleanup();



            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerInsuranceAddCapitalViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerInsuranceAddCapitalViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties

        private decimal __wPokerInsuranceAddCapital_ByCard;
        public decimal wPokerInsuranceAddCapital_ByCard {
            get {

                return __wPokerInsuranceAddCapital_ByCard;
            }
            set {
                Set(() => wPokerInsuranceAddCapital_ByCard, ref __wPokerInsuranceAddCapital_ByCard, value);
            }
        }

        private string __wPokerAuthor;
        public string wPokerAuthor {
            get {

                return __wPokerAuthor;
            }
            set {
                Set(() => wPokerAuthor, ref __wPokerAuthor, value);
            }
        }
        #endregion

        #region command
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL;
            ModuleTitle = Lang.typePOKERINSURANCEADDCAPITAL_Core;
            this.TitleName = Lang.typePOKERINSURANCEADDCAPITAL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //  LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (wPokerInsuranceAddCapital_ByCard < 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrAmountSmallerThanZero);
                return false;
            }
            if (wPokerInsuranceAddCapital_ByCard == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function


        private async void SaveData() {
            try {
                IsBusy = true;

                SetProcessPokerAddCapitalRequestRp PokeraddCapitalRp = new SetProcessPokerAddCapitalRequestRp();
                SetProcessPokerAddCapitalRequestRt pRt = new SetProcessPokerAddCapitalRequestRt();



                List<PokerAddCapitalItem> Item = new List<PokerAddCapitalItem>();
                Item.Add(new PokerAddCapitalItem {
                    RowID = 0,
                    PokerTranRID = ParamIn.bRowID,
                    PokaiAppRID = "",
                    AgentCodeIn = "",
                    CapitalType = "FILL",
                    CapitalAmt = __wPokerInsuranceAddCapital_ByCard,
                    CapitalMAmt = 0,
                    CompCommRate = 0,
                    AgentCommRate = 0,

                    UpdBy = base.UpdateUserRid ?? 0,
                    UUID = "",
                    HasIVR = "",

                    IVRPWD = ""

                });



                pRt.MainCompNo = LoginInfo.wCompNo;
                pRt.PokerAddCapitalList = Item.ToArray();

                PokeraddCapitalRp = await __repositoryDb.SetProcessPokerAddCapitalRequestAsync(pRt);
                if (PokeraddCapitalRp.msg == "OK") {
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + PokeraddCapitalRp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


        }
        #endregion

    }
}
