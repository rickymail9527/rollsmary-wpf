using RollsMary.Wcf.Interfaces;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class VIPService : IVIPService {

    }

}