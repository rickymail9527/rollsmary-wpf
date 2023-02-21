using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {
    public interface ICustomerModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {

        Task<GetCustomerDtlRp> GetCustomerList(CustomerRt rt);

        Task<GetCustomerRp> GetCustomerByRowID(GetByRowIdRt rt);

        Task<OnlyMsgRp> CreateUpdCustomer(CreateCustomerRt rt);
    }
}
