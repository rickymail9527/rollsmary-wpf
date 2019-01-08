using RollsMary.Accounting.Model;
using System;

namespace RollsMary.Accounting.Design {
    public class DesignDataService : IDataService {
        public void GetData(Action<DataItem, Exception> callback) {
            // Use this to create design time data

            var item = new DataItem("Welcome to MVVM Light [design]");
            callback(item, null);
        }
    }
}