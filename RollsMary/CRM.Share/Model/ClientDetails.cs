using RollsMary.Share.Models;
using System.Collections.ObjectModel;

namespace CRM.Share.Model {

    public class ClientDetails {
        public ObservableCollection<Option> Account { get; set; }
        public ObservableCollection<ClientInfo> Client = new ObservableCollection<ClientInfo>();
        public long RoomBookingNo { get; set; }
        public string RoomBookingRefNo { get; set; }
    }
}