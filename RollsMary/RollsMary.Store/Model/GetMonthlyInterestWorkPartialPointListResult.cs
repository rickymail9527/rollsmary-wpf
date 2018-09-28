namespace RollsMary.Store.StoreService {

    public partial class GetMonthlyInterestWorkPartialPointListResult {
        private string _wTempStatus;
        private bool _interestChk;

        public decimal wTConfrimPenalty {
            get {
                if (wConfrimPenalty.HasValue)
                    if (wConfrimPenalty.Value >= 0)
                        return wConfrimPenalty.Value;
                    else { //prevent negative numbers
                        wConfrimPenalty = 0; //in-case negative confirm penalty, as the control cannot handle the value, manually set the confirminstrestamount = interestamount
                        wConfrimInterestAmount = wInterestAmount;
                        return 0;
                    } else return 0;
            }
            set {
                wConfrimPenalty = value;
                RaisePropertyChanged("wTConfrimPenalty");
            }
        }

        public decimal wTConfrimPoint {
            get {
                if (wConfrimPoint.HasValue)
                    if (wConfrimPoint.Value >= 0)
                        return wConfrimPoint.Value;
                    else { //prevent negative numbers
                        wConfrimPenalty = 0; //in-case negative confirm penalty, as the control cannot handle the value, manually set the confirminstrestamount = interestamount
                        wConfrimInterestAmount = wInterestAmount;
                        return 0;
                    } else return 0;
            }
            set {
                wConfrimPoint = value;
                RaisePropertyChanged("wTConfrimPoint");
            }
        }

        public decimal wTConfrimInterestAmount {
            get {
                if (wConfrimInterestAmount.HasValue)
                    if (wConfrimInterestAmount.Value >= 0)
                        return wConfrimInterestAmount.Value;
                    else { //prevent negative numbers
                        wConfrimPenalty = 0; //in-case negative confirm penalty, as the control cannot handle the value, manually set the confirminstrestamount = interestamount
                        wConfrimInterestAmount = wInterestAmount;
                        return 0;
                    } else return 0;
            }
            set {
                wConfrimInterestAmount = value;
                RaisePropertyChanged("wTConfrimInterestAmount");
            }
        }

        public bool wInterestChk {
            get {
                if (wTempStatus.Equals("P")) // S
                    _interestChk = true;
                else
                    _interestChk = false;

                return _interestChk;
            }
            set {
                if (value) {
                    wTempStatus = "P"; // S
                } else {
                    wTempStatus = "A";
                }
                RaisePropertyChanged("wInterestChk");
            }
        }

        public string wTempStatus {
            get {
                if (string.IsNullOrEmpty(_wTempStatus))
                    _wTempStatus = wStatus;
                return _wTempStatus;
            }
            set {
                _wTempStatus = value;
                RaisePropertyChanged("wInterestChk");
                RaisePropertyChanged("wTempStatus");
            }
        }

        public bool wCanEditRecord {
            get {
                if ((wStatus ?? "").Equals("A"))
                    return true;
                if ((wStatus ?? "").Equals("S") || (wStatus ?? "").Equals("T") || (wStatus ?? "").Equals("P"))
                    return false;
                else return true;
            }
        }

        public bool wCanNotEditRecord {
            get {
                return !wCanEditRecord;
            }
        }

        public bool wEnableVoidBtn {
            get {
                if ((wStatus ?? "").Equals("A") || (wStatus ?? "").Equals("T") || (wStatus ?? "").Equals("P"))
                    return false;
                else if ((wStatus ?? "").Equals("S"))
                    return true;
                return false;
            }
        }

        public string wVoidBtnLabel {
            get {
                if ((wStatus ?? "").Equals("P"))
                    return Share.Resources.Lang.wStatus_P_InterestDist;
                else
                    return Share.Resources.Lang.wStatus_T_InterestCancel;
            }
        }

        public decimal wMaxPoint {
            get {
                return wOrgInterestAmount ?? 0 - wConfrimPenalty ?? 0 - wConfrimInterestAmount ?? 0;
            }
        }

        public decimal wMaxInterest {
            get {
                return wOrgInterestAmount ?? 0 - wConfrimPenalty ?? 0 - wConfrimPoint ?? 0;
            }
        }

        public bool _wHasChanged = false;
        public bool wHasChanged {
            get {
                return _wHasChanged;
            }
            set {
                _wHasChanged = value;
                RaisePropertyChanged("wHasChanged");
            }
        }

        //public event PropertyChangedEventHandler PropertyChanged;

        //public void RaisePropertyChanged(string propertyName) {
        //    if (PropertyChanged != null) {
        //        PropertyChanged(this,
        //            new PropertyChangedEventArgs(propertyName));
        //    }
        //}

        public decimal wTConfirmBFExpAmount {
            get {
                if (wConfirmBFExpAmount.HasValue)
                    if (wConfirmBFExpAmount.Value >= 0)
                        return wConfirmBFExpAmount.Value;
                    else { //prevent negative numbers
                        wConfirmBFExpAmount = 0;
                        return 0;
                    } else return 0;
            }
            set {
                wConfirmBFExpAmount = value;
                RaisePropertyChanged("wTConfirmBFExpAmount");
            }
        }

        public decimal wTConfirmBFExpCardAmount {
            get {
                if (wConfirmBFExpCardAmount.HasValue)
                    if (wConfirmBFExpCardAmount.Value >= 0)
                        return wConfirmBFExpCardAmount.Value;
                    else { //prevent negative numbers
                        wConfirmBFExpCardAmount = 0;
                        return 0;
                    } else return 0;
            }
            set {
                wConfirmBFExpCardAmount = value;
                RaisePropertyChanged("wTConfirmBFExpCardAmount");
            }
        }
    }
}