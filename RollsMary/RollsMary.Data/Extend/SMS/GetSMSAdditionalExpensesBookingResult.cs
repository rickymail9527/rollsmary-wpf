using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {
    public partial class GetSMSAdditionalExpensesBookingResult {
        private string _wExpDtStr;
             
        [DataMember]
        public string wExpDtStr {
            get {
                return ((DateTime)wExpDt).ToString("yyyy-MM-dd HH:mm");
            }
            set {
                _wExpDtStr = value;
            }
        }
     
    }
}