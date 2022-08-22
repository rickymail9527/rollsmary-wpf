using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateCompCreditResult {
        private string _wUpdByCName;
        public string wUpdByCName {
            get {
                return _wUpdByCName;
            }
            set {
                _wUpdByCName = value;
                RaisePropertyChanged("wUpdByCName");
            }
        }
    }
}
