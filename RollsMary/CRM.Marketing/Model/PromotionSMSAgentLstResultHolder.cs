using CRM.Marketing.MarketingService;
using RollsMary.Share.Resources;
using System;

namespace CRM.Marketing.Model {
    public class PromotionSMSAgentLstResultHolder : GetPromotionSMSAgentLstResult {

        #region Public Property

        private bool __wSelected = false;
        public bool wSelected {
            get { return __wSelected; }
            set {
                __wSelected = value;
                RaisePropertyChanged("wSelected");
            }
        }

        private string __wMessage = "";
        public string wMessage {
            get { return __wMessage; }
            set {
                __wMessage = value;
                RaisePropertyChanged("wMessage");
            }
        }

        private DateTime __wDate;
        public DateTime wDate {
            get { return __wDate; }
            set {
                __wDate = value;
                RaisePropertyChanged("wDate");
            }
        }


        private string __wTitle_wSex = "";
        public string wTitle_wSex {
            get { return __wTitle_wSex; }
            set {
                __wTitle_wSex = value;
                RaisePropertyChanged("wMessage");
            }
        }

        private bool __wAddManually = false;
        public bool wAddManually {
            get { return __wAddManually; }
            set {
                __wAddManually = value;
                RaisePropertyChanged("wAddManually");
            }
        }

        #endregion Public Property

        #region Constructor

        public PromotionSMSAgentLstResultHolder() {
        }

        public PromotionSMSAgentLstResultHolder(GetPromotionSMSAgentLstResult item) {
            base.wAgentCodeIn = item.wAgentCodeIn;
            base.wAgentCode_Display = item.wAgentCode_Display;
            base.wCName = item.wCName;
            base.wNickName = item.wNickName;
            base.wRolling = item.wRolling == 0 ? 0 : item.wRolling / 10000;
            base.wSex = item.wSex;
            base.wSMSTel = item.wSMSTel;

            if (item.wSex == 'M')
                wTitle_wSex = Lang.wMale;
            else if (item.wSex == 'F')
                wTitle_wSex = Lang.wFemale;

        }

        #endregion Constructor
    }
}
