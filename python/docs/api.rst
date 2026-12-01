API Reference
=============

.. module:: core_lib

.. data:: __version__
   :type: str

   The package version, e.g. ``"0.1.0"`` (the same as the C++ ``core::version``).

Functions
---------

.. autofunction:: core_lib.example.scale_matrix

Logging
-------

.. automodule:: core_lib.logger
   :no-members:

.. autoclass:: core_lib.logger.Level
   :members:
   :undoc-members:

.. autoclass:: core_lib.logger.Logger
   :members: get, set_level, get_level, forward_to_python_logging, trace, debug, info,
      warn, error, critical, flush

.. autodata:: core_lib.logger.PYTHON_LOGGER_NAME

.. autodata:: core_lib.logger.TRACE

Arithmetic functions
--------------------

.. autofunction:: core_lib.math.add

.. autofunction:: core_lib.math.subtract

.. autofunction:: core_lib.math.multiply

.. autofunction:: core_lib.math.divide
