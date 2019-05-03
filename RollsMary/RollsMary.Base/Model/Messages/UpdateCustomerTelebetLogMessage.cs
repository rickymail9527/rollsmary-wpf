using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {
	public class UpdateCustomerTelebetLogMessage : MessageBase {
		public string pCustomerID { get; set; }
	}
}
