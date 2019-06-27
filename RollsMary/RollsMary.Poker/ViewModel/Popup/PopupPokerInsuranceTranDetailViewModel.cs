
using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerInsuranceTranDetailViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm


            base.Cleanup();



            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerInsuranceTranDetailViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerInsuranceTranDetailViewModel() {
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


        private ICommand __Call_EditPokerInsDtlCommand;
        public ICommand Call_EditPokerInsDtlCommand {
            get {
                if (__Call_EditPokerInsDtlCommand == null) {
                    __Call_EditPokerInsDtlCommand = new RelayCommand<object>((param) => Call_EditPokerInsDtl(param));
                }
                return __Call_EditPokerInsDtlCommand;
            }
        }


        private void Call_EditPokerInsDtl(object pRecord) {

            GetPokerInsuranceTranDtl_byInsRIDResult GetPokerInsuranceTranDtlData = pRecord as GetPokerInsuranceTranDtl_byInsRIDResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerInsuranceTranDtlData,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEBETTING,
                bFlowCd = "POPPOPUPPOKEREDITINSURANCEDTL",
                bRowID = GetPokerInsuranceTranDtlData.PokerInsTranRID,
                bRowID2 = ParamIn.bRowID
            };
            CreatePopup(typeof(PopupPokerInsuranceBettingView), _param.bFunctionCd, _param, true);
        }



        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL;
            ModuleTitle = Lang.typePOKERINSURANCEADDCAPITAL_Core;
            this.TitleName = Lang.typePOKERINSURANCEADDCAPITAL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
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

            base.Run_SaveCommand();
        }

        #endregion

        #region private function


        private async void LoadData() {
            try {
                IsBusy = true;

                GetPokerInsuranceTranDtl_byInsRIDRt _pRt = new GetPokerInsuranceTranDtl_byInsRIDRt() {
                    pPokerInsTranRID = ParamIn.bRowID2
                };
                GetPokerInsuranceTranDtl_byInsRIDRp _pRp = await __repositoryDb.GetPokerInsuranceTranDtl_byInsRIDAsync(_pRt);
                PokerInsuranceTranDtlLst = new DataList<GetPokerInsuranceTranDtl_byInsRIDResult>(_pRp.wLst);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn == null) {
                pRtn = new ModelBase();
            }


            if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCEBETTING)
                LoadData();




            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }





        private async void SaveData() {
            try {
                IsBusy = true;


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


        }
        #endregion

        #region Binding



        private DataList<GetPokerInsuranceTranDtl_byInsRIDResult> __PokerInsuranceTranDtlLst;

        public DataList<GetPokerInsuranceTranDtl_byInsRIDResult> PokerInsuranceTranDtlLst {
            get { return __PokerInsuranceTranDtlLst; }
            set { Set(() => PokerInsuranceTranDtlLst, ref __PokerInsuranceTranDtlLst, value); }
        }

        #endregion
    }
}
