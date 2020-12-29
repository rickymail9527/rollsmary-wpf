using System;
using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Share.Models.SUNERP_EX {
    public class GetRemittanceTranExchangeHeaderModel : INotifyPropertyChanged {



        public event PropertyChangedEventHandler PropertyChanged;

        public string AgentCodeIn { get; set; }

        public double Amt_CR { get; set; }
        public double Amt_CS { get; set; }

        public string TranType { get; set; }

        public string TranTypeRecStatus {
            get {
                return TranType + RecStatus;
            }
        }

        public DateTime CrtTimestampSync { get; set; }
        public string BatchUUID { get; set; }
        public string UUID { get; set; }

        public DateTime UpdDtExchange { get; set; }

        public string IsPriority { get; set; }
        public int RecStatus { get; set; }

        public long UpdBy { get; set; }
        public long AuthBy { get; set; }

        public string UpdByCName { get; set; }
        public string AuthByCName { get; set; }

        public long UpdByExchange { get; set; }
        public long AuthByExchange { get; set; }

        public string UpdByExchangeCName { get; set; }
        public string AuthByExchangeCName { get; set; }

        public string ReservedByCName { get; set; }

        public string ResponseStatus { get; set; }
        public bool WithStore { get; set; }
        public string RecStatusExchange { get; set; }

        public string CancelRemark { get; set; }

        private bool __wIsSelected = true;
        public bool wIsSelected { get { return __wIsSelected; } set { __wIsSelected = value; RaisePropertyChanged("wIsSelected"); } }
        public List<GetRemittanceTranExchangeModel> SubList { get; set; }


        public bool VisReservBtn { get { return RecStatusExchange == "A"; } }
        public bool VisExchangeBtn { get { return RecStatusExchange == "R"; } }
        public bool VisExchangeDtlBtn { get { return RecStatusExchange == "T"; } }

        private void RaisePropertyChanged(string propertyName) {
            PropertyChangedEventHandler propertyChanged = PropertyChanged;
            if (propertyChanged != null)
                propertyChanged(this, new PropertyChangedEventArgs(propertyName));
        }
        

        public string FmAgentCodeIn { get; set; }


        private bool _CanExchange = false;
        public bool CanExchange { get { return _CanExchange; } set { _CanExchange = value; } }

    }
}
