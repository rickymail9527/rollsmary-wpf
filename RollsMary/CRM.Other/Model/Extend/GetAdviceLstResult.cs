namespace CRM.Other.OtherService {
    partial class GetAdviceLstResult {       
        public bool wIsChecked {
            get { if (wIsHighPriority == 'Y')
                        return true;
                   return false;
            }
            set {
                /*__wIsChecked = value;*/
                RaisePropertyChanged("wIsChecked");
            }
        }
    }
}
