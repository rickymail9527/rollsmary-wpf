using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentWinLossViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentWinLossViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();

        public UcCRMBarAgentWinLossViewModel() {
            CNYCommand = new RelayCommand(OnCNYCommand);
        }
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters
        private string __txtWinLossRatio_LastMth;
        public string txtWinLossRatio_LastMth {
            get { return __txtWinLossRatio_LastMth; }
            set {
                Set(() => txtWinLossRatio_LastMth, ref __txtWinLossRatio_LastMth, value);
            }
        }
        private decimal __wWinLossRatio_LastMth = decimal.Zero;
        public decimal wWinLossRatio_LastMth {
            get { return __wWinLossRatio_LastMth; }
            set {
                Set(() => wWinLossRatio_LastMth, ref __wWinLossRatio_LastMth, value);
            }
        }

        private string __txtWinLossRatio;
        public string txtWinLossRatio {
            get { return __txtWinLossRatio; }
            set {
                Set(() => txtWinLossRatio, ref __txtWinLossRatio, value);
            }
        }

        private decimal __wWinLossRatio = decimal.Zero;
        public decimal wWinLossRatio {
            get { return __wWinLossRatio; }
            set {
                Set(() => wWinLossRatio, ref __wWinLossRatio, value);
            }
        }

        private List<SUNCRM_GetAgentGamingProductsResult> __GetAgentGamingProductsList;
        public List<SUNCRM_GetAgentGamingProductsResult> GetAgentGamingProductsList {
            get { return __GetAgentGamingProductsList; }
            set {
                Set(() => GetAgentGamingProductsList, ref __GetAgentGamingProductsList, value);
            }
        }

        private List<SUNCRM_GetAgentWinLossDtlResult> __GetAgentWinLossDtlList;
        public List<SUNCRM_GetAgentWinLossDtlResult> GetAgentWinLossDtlList {
            get { return __GetAgentWinLossDtlList; }
            set {
                Set(() => GetAgentWinLossDtlList, ref __GetAgentWinLossDtlList, value);

                LoadRatio();
            }
        }


        private string __ShowWinLossType;
        public string ShowWinLossType {
            get { return __ShowWinLossType; }
            set {
                Set(() => ShowWinLossType, ref __ShowWinLossType, value);

                //ReloadShowLst();
                LoadRatio();

            }
        }

        private string __ShowWinLossLocation;
        public string ShowWinLossLocation {
            get { return __ShowWinLossLocation; }
            set {
                Set(() => ShowWinLossLocation, ref __ShowWinLossLocation, value);

                //ReloadShowLst();
                SetWinLossType();
            }
        }

        private char __IsCNY = 'N';
        public char IsCNY {
            get { return __IsCNY; }
            set {
                Set(() => IsCNY, ref __IsCNY, value);

                //ReloadShowLst();
            }
        }

        #endregion

        #region public functions
        public RelayCommand CNYCommand { get; private set; }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }


        public void SetWinLossType() {

            ShowWinLossType = "A";
        }

        public void LoadRatio() {
            string Location = AgentGamingProductsLocationLst.Options.Where(x => x.Key.Equals(ShowWinLossLocation)).FirstOrDefault().wDescr;
            string Type = AgentGamingProductsTypeLst.Options.Where(x => x.Key.Equals(ShowWinLossType)).FirstOrDefault().wDescr;
            string CurrCode = IsCNY == 'Y' ? "CNY" : "ALL";

            txtWinLossRatio = Lang.txtWinLossRatio_History + " (" + Location + " | " + Type + " )";
            txtWinLossRatio_LastMth = Lang.txtWinLossRatio_LastMth + " (" + Location + " | " + Type + " )";

            wWinLossRatio_LastMth = decimal.Zero;
            wWinLossRatio = decimal.Zero;
            SUNCRM_GetAgentGamingProductsResult prodLst = new SUNCRM_GetAgentGamingProductsResult();
            try {
                prodLst = GetAgentGamingProductsList.Where(x => x.wLocation.Equals(ShowWinLossLocation)).FirstOrDefault();

                if (prodLst.wHasLocation == 'Y') {

                    switch (ShowWinLossType) {
                        case "A":
                            if (prodLst.wHasAPlay == 'N') return;
                            break;
                        case "B":
                            if (prodLst.wHasBPlay == 'N') return;
                            break;
                        case "T":
                            if (prodLst.wHasTelb == 'N') return;
                            break;
                        case "Y":
                            if (prodLst.wHasOperate == 'N') return;
                            break;
                    }

                    SUNCRM_GetAgentWinLossDtlResult winlossLst = new BaseService.SUNCRM_GetAgentWinLossDtlResult();
                    wWinLossRatio_LastMth = (GetAgentWinLossDtlList.Where(x => x.wLocation.Equals(ShowWinLossLocation) && x.wCurrCode.Equals(CurrCode) && x.wType.Equals(ShowWinLossType)).FirstOrDefault().wWinLossRatio_LastMth ?? 0);//.ToString(ConstantString.STR_AMT_FORMAT_TWO);
                    wWinLossRatio = (GetAgentWinLossDtlList.Where(x => x.wLocation.Equals(ShowWinLossLocation) && x.wCurrCode.Equals(CurrCode) && x.wType.Equals(ShowWinLossType)).FirstOrDefault().wWinLossRatio ?? 0);//.ToString(ConstantString.STR_AMT_FORMAT_TWO);

                }
            } catch (Exception ex) {

            }

        }


        #endregion public functions

        #region private functions

        private void OnCNYCommand() {
            IsCNY = IsCNY == 'N' ? 'Y' : 'N';
        }
        #endregion private functions
    }
}
