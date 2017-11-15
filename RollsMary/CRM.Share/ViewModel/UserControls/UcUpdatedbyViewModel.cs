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

        //public DateTime? wExpenseDateTime {
        //    get { return _UcDateVM.wDateTime ; }
        //}

        private DateTime? _wUpdDt;

        public DateTime? wUpdDt {
            get { return _wUpdDt; }
            set { Set(() => wUpdDt, ref _wUpdDt, value); }
        }

        private string _wUpdByCName;

        public string wUpdByCName {
            get { return _wUpdByCName; }
            set { Set(() => wUpdByCName, ref _wUpdByCName, value); }
        }

        private string _wCreatedByCName;

        public string wCreatedByCName {
            get { return _wCreatedByCName; }
            set { Set(() => wCreatedByCName, ref _wCreatedByCName, value); }
        }

        private DateTime? _wCreateDate;

        public DateTime? wCreateDate {
            get { return _wCreateDate; }
            set { Set(() => wCreateDate, ref _wCreateDate, value); }
        }

        private bool _isEnable;

        public bool IsEnable {
            get { return this._isEnable; }
            set {
                Set(() => IsEnable, ref _isEnable, value);
                RaisePropertyChanged("IsShow");
            }
        }

        private bool __IsShow;

        public bool IsShow {
            get { return this.__IsShow; }
            set {
                Set(() => IsShow, ref __IsShow, value);
                RaisePropertyChanged("IsEnable");
            }
        }

        #endregion "getters and setters"
    }
}