using System.ComponentModel;

namespace RollsMary.Agent.Model {
    public class AgentAuthAccessModel : INotifyPropertyChanged {
        private bool _wAu_Comm;
        public bool wAu_Comm {
            get { return _wAu_Comm; }
            set {
                _wAu_Comm = value;
                OnPropertyChanged("wAu_Comm");
            }
        }

        private bool _wAu_Store;
        public bool wAu_Store {
            get { return _wAu_Store; }
            set {
                _wAu_Store = value;
                OnPropertyChanged("wAu_Store");
            }
        }

        private bool _wAu_IOU;
        public bool wAu_IOU {
            get { return _wAu_IOU; }
            set {
                _wAu_IOU = value;
                OnPropertyChanged("wAu_IOU");
            }
        }

        private bool _wAu_ALL_Exp_Auth;
        public bool wAu_ALL_Exp_Auth {
            get { return _wAu_ALL_Exp_Auth; }
            set {
                _wAu_ALL_Exp_Auth = value;

                if (value) {
                    wAu_Free_Car = true;
                    wAu_Charged_Car = true;
                    wAu_Place_Expense_Cate_F = true;
                    wAu_Signthe_Bill = true;
                    wAu_Room = true;
                    wAu_Boat = true;
                    wAu_Ticket = true;
                    wAu_Flight = true;
                    wAu_Show_Ticket = true;
                    wAu_Checkin_Booking = true;
                    wAu_Private_Plane_Booking = true;
                    wAu_Visa = true;
                    wAu_Shopping = true;
                    wAu_Yacht = true;
                    //wAu_Sun_Trip = true;
                } else {
                    wAu_Free_Car = false;
                    wAu_Charged_Car = false;
                    wAu_Place_Expense_Cate_F = false;
                    wAu_Signthe_Bill = false;
                    wAu_Room = false;
                    wAu_Boat = false;
                    wAu_Ticket = false;
                    wAu_Flight = false;
                    wAu_Show_Ticket = false;
                    wAu_Checkin_Booking = false;
                    wAu_Private_Plane_Booking = false;
                    wAu_Visa = false;
                    wAu_Shopping = false;
                    wAu_Yacht = false;
                    //wAu_Sun_Trip = false;
                }
                OnPropertyChanged("wAu_ALL_Exp_Auth");
            }
        }

        private bool _wAu_Free_Car;
        public bool wAu_Free_Car {
            get { return _wAu_Free_Car; }
            set {
                _wAu_Free_Car = value;
                OnPropertyChanged("wAu_Free_Car");
            }
        }

        private bool _wAu_Charged_Car;
        public bool wAu_Charged_Car {
            get { return _wAu_Charged_Car; }
            set {
                _wAu_Charged_Car = value;
                OnPropertyChanged("wAu_Charged_Car");
            }
        }

        private bool _wAu_Place_Expense_Cate_F;
        public bool wAu_Place_Expense_Cate_F {
            get { return _wAu_Place_Expense_Cate_F; }
            set {
                _wAu_Place_Expense_Cate_F = value;
                OnPropertyChanged("wAu_Place_Expense_Cate_F");
            }
        }

        private bool _wAu_Signthe_Bill;
        public bool wAu_Signthe_Bill {
            get { return _wAu_Signthe_Bill; }
            set {
                _wAu_Signthe_Bill = value;
                OnPropertyChanged("wAu_Signthe_Bill");
            }
        }

        private bool _wAu_Room;
        public bool wAu_Room {
            get { return _wAu_Room; }
            set {
                _wAu_Room = value;
                OnPropertyChanged("wAu_Room");
            }
        }

        private bool _wAu_Boat;
        public bool wAu_Boat {
            get { return _wAu_Boat; }
            set {
                _wAu_Boat = value;
                OnPropertyChanged("wAu_Boat");
            }
        }

        private bool _wAu_Ticket;
        public bool wAu_Ticket {
            get { return _wAu_Ticket; }
            set {
                _wAu_Ticket = value;
                OnPropertyChanged("wAu_Ticket");
            }
        }

        private bool _wAu_Flight;
        public bool wAu_Flight {
            get { return _wAu_Flight; }
            set {
                _wAu_Flight = value;
                OnPropertyChanged("wAu_Flight");
            }
        }

        private bool _wAu_Show_Ticket;
        public bool wAu_Show_Ticket {
            get { return _wAu_Show_Ticket; }
            set {
                _wAu_Show_Ticket = value;
                OnPropertyChanged("wAu_Show_Ticket");
            }
        }

        private bool _wAu_Checkin_Booking;
        public bool wAu_Checkin_Booking {
            get { return _wAu_Checkin_Booking; }
            set {
                _wAu_Checkin_Booking = value;
                OnPropertyChanged("wAu_Checkin_Booking");
            }
        }

        private bool _wAu_Private_Plane_Booking;
        public bool wAu_Private_Plane_Booking {
            get { return _wAu_Private_Plane_Booking; }
            set {
                _wAu_Private_Plane_Booking = value;
                OnPropertyChanged("wAu_Private_Plane_Booking");
            }
        }

        private bool _wAu_Visa;
        public bool wAu_Visa {
            get { return _wAu_Visa; }
            set {
                _wAu_Visa = value;
                OnPropertyChanged("wAu_Visa");
            }
        }

        private bool _wAu_Shopping;
        public bool wAu_Shopping {
            get { return _wAu_Shopping; }
            set {
                _wAu_Shopping = value;
                OnPropertyChanged("wAu_Shopping");
            }
        }

        private bool _wAu_Yacht;
        public bool wAu_Yacht {
            get { return _wAu_Yacht; }
            set {
                _wAu_Yacht = value;
                OnPropertyChanged("wAu_Yacht");
            }
        }

        private bool _wAu_Sun_Trip;
        public bool wAu_Sun_Trip {
            get { return _wAu_Sun_Trip; }
            set {
                _wAu_Sun_Trip = value;
                OnPropertyChanged("wAu_Sun_Trip");
            }
        }

        private bool _wAu_Wallet;
        public bool wAu_Wallet {
            get { return _wAu_Wallet; }
            set {
                _wAu_Wallet = value;
                OnPropertyChanged("wAu_Wallet");
            }
        }

        private bool _wAu_Check_Point;
        public bool wAu_Check_Point {
            get { return _wAu_Check_Point; }
            set {
                _wAu_Check_Point = value;
                OnPropertyChanged("wAu_Check_Point");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
