using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using System;

namespace CRM.Share.ViewModel {

    public class UcUpdatedbyViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcUpdatedbyViewModel>(TypeKey);
            /**************************************************************/
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCUPDATEDBY;
            ModuleTitle = "Uc Updated By";
            wUpdDt = DateTime.Now;
            wCreateDate = DateTime.Now;
        }

        #region "getters and setters"

        private DateTime? __wUpdDt;
        public DateTime? wUpdDt {
            get { return __wUpdDt; }
            set { Set(() => wUpdDt, ref __wUpdDt, value); }
        }

        private string __wUpdByCName;
        public string wUpdByCName {
            get { return __wUpdByCName; }
            set { Set(() => wUpdByCName, ref __wUpdByCName, value); }
        }

        private string __wCreatedByCName;
        public string wCreatedByCName {
            get { return __wCreatedByCName; }
            set { Set(() => wCreatedByCName, ref __wCreatedByCName, value); }
        }

        private DateTime? __wCreateDate;
        public DateTime? wCreateDate {
            get { return __wCreateDate; }
            set { Set(() => wCreateDate, ref __wCreateDate, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
                RaisePropertyChanged("IsShow");
            }
        }

        private bool __IsShow;
        public bool IsShow {
            get { return __IsShow; }
            set {
                Set(() => IsShow, ref __IsShow, value);
                RaisePropertyChanged("IsEnable");
            }
        }
        #endregion "getters and setters"
    }
}