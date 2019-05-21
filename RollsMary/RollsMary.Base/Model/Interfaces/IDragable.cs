using System;

namespace RollsMary.Base.Model {

    public interface IDragable {

        /// <summary>
        /// Type of the data item
        /// </summary>
        Type DataType { get; }

        Type EnviornmentDataType { get; }

        /// <summary>
        /// Remove the object from the collection
        /// </summary>
        void Remove(object i);

        void TouchLeave(object pObject);

        void Drag(object pObject);
    }
}