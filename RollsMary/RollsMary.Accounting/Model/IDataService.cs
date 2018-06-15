using System;

namespace RollsMary.Accounting.Model {
    public interface IDataService {
        void GetData(Action<DataItem, Exception> callback);
    }
}
