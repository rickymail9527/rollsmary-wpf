using System;
using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class CRMBarScheduleTableLst : INotifyPropertyChanged {

        private DateTime _wDate;
        public DateTime wDate {
            get { return _wDate; }
            set {
                _wDate = value;
                OnPropertyChanged("wDate");
            }
        }



        private bool _wIsToday;
        public bool wIsToday {
            get { return _wIsToday; }
            set {
                _wIsToday = value;
                OnPropertyChanged("wIsToday");
            }
        }


        private string _wWeekDay;
        public string wWeekDay {
            get { return _wWeekDay; }
            set {
                _wWeekDay = value;
                OnPropertyChanged("wWeekDay");
            }
        }

        private string _wDay;
        public string wDay {
            get { return _wDay; }
            set {
                _wDay = value;
                OnPropertyChanged("wDay");
            }
        }

        private bool _wIsInOut;
        public bool wIsInOut {
            get { return _wIsInOut; }
            set {
                _wIsInOut = value;
                OnPropertyChanged("wIsInOut");
            }
        }

        private bool _wIsIn;
        public bool wIsIn {
            get { return _wIsIn; }
            set {
                _wIsIn = value;
                OnPropertyChanged("wIsIn");
            }
        }

        private bool _wIsOut;
        public bool wIsOut {
            get { return _wIsOut; }
            set {
                _wIsOut = value;
                OnPropertyChanged("wIsOut");
            }
        }

        private bool _wIsOn;
        public bool wIsOn {
            get { return _wIsOn; }
            set {
                _wIsOn = value;
                OnPropertyChanged("wIsOn");
            }
        }

        private bool _wIsInFloor;
        public bool wIsInFloor {
            get { return _wIsInFloor; }
            set {
                _wIsInFloor = value;
                OnPropertyChanged("wIsInFloor");
            }
        }

        private bool _wIsOnFloor;
        public bool wIsOnFloor {
            get { return _wIsOnFloor; }
            set {
                _wIsOnFloor = value;
                OnPropertyChanged("wIsOnFloor");
            }
        }

        private bool _wIsGaming;
        public bool wIsGaming {
            get { return _wIsGaming; }
            set {
                _wIsGaming = value;
                OnPropertyChanged("wIsGaming");
            }
        }

        private bool _wIsPoker;
        public bool wIsPoker {
            get { return _wIsPoker; }
            set {
                _wIsPoker = value;
                OnPropertyChanged("wIsPoker");
            }
        }

        private bool _wIsTel;
        public bool wIsTel {
            get { return _wIsTel; }
            set {
                _wIsTel = value;
                OnPropertyChanged("wIsTel");
            }
        }

        private bool _wIsContact;
        public bool wIsContact {
            get { return _wIsContact; }
            set {
                _wIsContact = value;
                OnPropertyChanged("wIsContact");
            }
        }

        private bool _wIsGift;
        public bool wIsGift {
            get { return _wIsGift; }
            set {
                _wIsGift = value;
                OnPropertyChanged("wIsGift");
            }
        }

        private bool _wIsFlight;
        public bool wIsFlight {
            get { return _wIsFlight; }
            set {
                _wIsFlight = value;
                OnPropertyChanged("wIsFlight");
            }
        }

        private bool _wIsLimo;
        public bool wIsLimo {
            get { return _wIsLimo; }
            set {
                _wIsLimo = value;
                OnPropertyChanged("wIsLimo");
            }
        }

        private bool _wIsHotel;
        public bool wIsHotel {
            get { return _wIsHotel; }
            set {
                _wIsHotel = value;
                OnPropertyChanged("wIsHotel");
            }
        }

        private bool _wIsTicket;
        public bool wIsTicket {
            get { return _wIsTicket; }
            set {
                _wIsTicket = value;
                OnPropertyChanged("wIsTicket");
            }
        }

        private bool _wIsRestaurant;
        public bool wIsRestaurant {
            get { return _wIsRestaurant; }
            set {
                _wIsRestaurant = value;
                OnPropertyChanged("wIsRestaurant");
            }
        }

        private bool _wIsHelicopter;
        public bool wIsHelicopter {
            get { return _wIsHelicopter; }
            set {
                _wIsHelicopter = value;
                OnPropertyChanged("wIsHelicopter");
            }
        }

        private bool _wIsFerry;
        public bool wIsFerry {
            get { return _wIsFerry; }
            set {
                _wIsFerry = value;
                OnPropertyChanged("wIsFerry");
            }
        }

        private bool _wIsStarService;
        public bool wIsStarService {
            get { return _wIsStarService; }
            set {
                _wIsStarService = value;
                OnPropertyChanged("wIsStarService");
            }
        }

        private bool _wIsCheckinService;
        public bool wIsCheckinService {
            get { return _wIsCheckinService; }
            set {
                _wIsCheckinService = value;
                OnPropertyChanged("wIsCheckinService");
            }
        }

        private bool _wIsPickupService;
        public bool wIsPickupService {
            get { return _wIsPickupService; }
            set {
                _wIsPickupService = value;
                OnPropertyChanged("wIsPickupService");
            }
        }

        private bool _wIsYacht;
        public bool wIsYacht {
            get { return _wIsYacht; }
            set {
                _wIsYacht = value;
                OnPropertyChanged("wIsYacht");
            }
        }

        private bool _wIsTrain;
        public bool wIsTrain {
            get { return _wIsTrain; }
            set {
                _wIsTrain = value;
                OnPropertyChanged("wIsTrain");
            }
        }

        private bool _wIsOther;
        public bool wIsOther {
            get { return _wIsOther; }
            set {
                _wIsOther = value;
                OnPropertyChanged("wIsOther");
            }
        }

        private bool _wIsComplain;
        public bool wIsComplain {
            get { return _wIsComplain; }
            set {
                _wIsComplain = value;
                OnPropertyChanged("wIsComplain");
            }
        }

        private bool _wIsAdvice;
        public bool wIsAdvice {
            get { return _wIsAdvice; }
            set {
                _wIsAdvice = value;
                OnPropertyChanged("wIsAdvice");
            }
        }

        private bool _wIsRequest;
        public bool wIsRequest {
            get { return _wIsRequest; }
            set {
                _wIsRequest = value;
                OnPropertyChanged("wIsRequest");
            }
        }

        private string _wHeadColor = "#daebeb";
        public string wHeadColor {
            get { return _wHeadColor; }
            set {
                _wHeadColor = value;
                OnPropertyChanged("wHeadColor");
            }
        }

        private string _wBackColor = "Transparent";
        public string wBackColor {
            get { return _wBackColor; }
            set {
                _wBackColor = value;
                OnPropertyChanged("wBackColor");
            }
        }

        private bool _IsShowLeft;
        public bool IsShowLeft {
            get { return _IsShowLeft; }
            set {
                _IsShowLeft = value;
                OnPropertyChanged("IsShowLeft");
            }
        }

        private bool _IsShowRight;
        public bool IsShowRight {
            get { return _IsShowRight; }
            set {
                _IsShowRight = value;
                OnPropertyChanged("IsShowRight");
            }
        }





        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
