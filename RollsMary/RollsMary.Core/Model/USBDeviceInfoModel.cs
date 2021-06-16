namespace RollsMary.Core.Model {

    public class USBDeviceInfoModel {
        public USBDeviceInfoModel(string pDeviceID, string pNpDeviceID, string description) {
            DeviceID = pDeviceID;
            PnpDeviceID = pNpDeviceID;
            Description = description;
        }
        public string DeviceID { get; private set; }
        public string PnpDeviceID { get; private set; }
        public string Description { get; private set; }
        public string ID { get; private set; }
        public string DeviceName { get; private set; }
    }
}