namespace CRM.Marketing.MarketingService {
    partial class GetContactTranParticipantLstResult {
        public bool wIsChecked {
            get {
                if (wParticipated == 'Y')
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
