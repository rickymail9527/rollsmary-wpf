using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class SetPassengerDetailsResult {
        [DataMember]
        public string wTakeOffDtStr { get; set; }
    }
}
