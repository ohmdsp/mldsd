# MATLAB code to make the training pictures

Makes the `chirp`, `cw` and `hop` spectrogram pictures used by `TF_DSD_Tutorial.ipynb`.
No toolboxes are needed.

```matlab
make_dataset("multi/train", Count=5000, Seed=1)
make_dataset("multi/test",  Count=1000, Seed=2)
```

Then set the data folder in the notebook to the `multi` folder.

- `make_dataset.m` - writes the folders of pictures (255 x 255, gray)
- `dataset_demo.m` - shows examples from weak to strong signals
- `make_example.m` - one random example. Change this to use other signals or settings
- `chirp_signal.m`, `hop_signal.m`, `bpsk_signal.m` - the signals
- `spectrogram_image.m` - turns a signal into a picture

The signal-to-noise ratio is the signal power over the noise power in the whole
2000 Hz band. It is in the file name: `posex_n3.52db_17.jpg` is -3.52 dB.

**All types are made the same way.** Noise level, windows, filtering and the other
signals in the picture follow the same rules for `chirp`, `hop` and `cw`. If they
didn't, a network could learn those differences and score well without learning the
signals. Keep this in mind when you change `make_example.m`.
