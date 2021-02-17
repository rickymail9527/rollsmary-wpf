using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Place.Model {
    public class TableStatusModel : ModelBase {
        private string __cageName = "";
        public string CageName { get { return __cageName; } set { __cageName = value; } }

        private string __numberOfTableAvailable = "";
        public string NumberOfTableAvailableStr { get { return __numberOfTableAvailable; } set { __numberOfTableAvailable = value; } }

        private string __numberOfRoomAvailable = "";
        public string NumberOfRoomAvailableStr { get { return __numberOfRoomAvailable; } set { __numberOfRoomAvailable = value; } }

        private string __numberOfRouteMachine = "";
        public string NumberOfRouteMachineStr { get { return __numberOfRouteMachine; } set { __numberOfRouteMachine = value; } }

        private string __numberOfCustomer = "";
        public string NumberOfCustomerStr { get { return __numberOfCustomer; } set { __numberOfCustomer = value; } }
    }
}
