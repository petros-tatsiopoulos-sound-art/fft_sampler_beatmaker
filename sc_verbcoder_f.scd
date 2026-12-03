///server////////////////
(
s.options.memSize=8192*32;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////interface////////////////
s.options.numOutputBusChannels=2;
//s.options.numInputBusChannels=2;
s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recording settings////////////////
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="intemper6"
);


(
s.waitForBoot{
(
Buffer.freeAll;
~c1=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:0);
~c2=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:1);
//~c3=Buffer.read(s,"C:/Users/ptat9/Documents/process.mp3");
);
})
(
Tdef(\s, {

~frames=(512);
///512 is for mp3
////partial size
//((44100/512)*232)
({
 ~n = 64;
~idx = Array.fill(~n, { |i|
((i / (~n - 1)).linexp(0, 1, 1, 232) - 1).round.asInteger
});
~idx.postln;
}.defer);

(
~count=1024;
thisThread.randSeed = 1923;
~a=~count.collect{pi.rand2};
~b=~count.collect{0.5pi.rand2};
~theta=~count.collect{|i| ~a.[i]};
~phi=~count.collect{|i| ~b.[i]};
);

(
SynthDef(\sampl, {
arg rate=1, pos=0, trig=1, theta=0, m=0, s2=1, mix=1;
var buffer, sample, sample1, render, spec, count=(~n-1), re=1.neg, rep, x, y, z;
var buffer1, render1, spec1, sig, sig1, n=0, set;
var env, gate, scale, az, el, ambi, gain=1, material=0.01;

buffer = PlayBuf.ar(1,~c1.bufnum, (BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1);
buffer1 = PlayBuf.ar(1,~c2.bufnum, (BufRateScale.kr(~c2.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1);

env=EnvGen.ar(Env.perc(material,BufRateScale.kr(~c1.bufnum)),Trig.kr(Changed.kr(Impulse.kr(trig,0.001))), doneAction:0);

sample = LocalBuf(~frames);
sample1 = LocalBuf(~frames);

ambi = exp(Complex(0,1)*theta);
n=m;
gain=s2;

count.do{
re = (re+1);
rep = (re+1);

render = FFT(sample, in:buffer);
render1 = FFT(sample1, in:buffer1);

spec = render.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);
spec1 = render1.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);

az = 	(ambi.real*~theta.[re]).clip2(0.1pi);
el =(ambi.imag*~phi.[re]).clip2(0.1pi);

set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
(Complex(sin(el*n),sin(el*n)).rho))/2.sqrt;

x = (cos(az) * cos(el) * set);
y = (sin(az) * cos(el) * set);
z = (sin(el) * set);

sig = FreeVerb.ar(IFFT.ar(spec),mix:env+mix, room:z.fold2(1).abs);
sig1 = FreeVerb.ar(IFFT.ar(spec1),mix:env+mix, room:z.fold2(1).abs);

Out.ar(0,Pan2.ar(LeakDC.ar(sig,mul: gain).fold2(1.sqrt), x.wrap2(1)));
Out.ar(0,Pan2.ar(LeakDC.ar(sig1,mul: gain).fold2(1.sqrt), y.wrap2(1)));
};

}).add
);

60.wait;
(
~sampl=Synth.new(\sampl).register;
(MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);
(MIDIdef.cc(\knob_position, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, ~c1.numFrames);
value.postln;
~sampl.set(\pos, value)}, 0));
);

(MIDIdef.cc(\knob0rate, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.125, 4);
value.postln;
~sampl.set(\rate, value)}, 1));

(MIDIdef.cc(\knob1angle, {|val, num, chan|
var value;
value = val.linlin(0, 127, pi.neg, pi);
value.postln;
~sampl.set(\theta, value)}, 2));

(MIDIdef.cc(\knob2triger, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*7).neg, (16256*5));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\trig, state)}, 3));

(MIDIdef.cc(\knob4harm, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, 5).round(1).asInteger;
value.postln;
~sampl.set(\m, value)}, 4));

(MIDIdef.cc(\knob5mag, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.0001, 1);
value.postln;
~sampl.set(\mix, value)}, 5));

(MIDIdef.cc(\knob6phase, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.0001, 4);
value.postln;
~sampl.set(\s2, value)}, 6));
);
0.01.wait;
'loaded'.postln
});
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////init////////////////////
Tdef(\s).play;
)

//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);
//////recorder
(
{Out.ar(2,SoundIn.ar(0,mul:4))}.play;
s.record(bus:2, numChannels:1,duration:(60*8));
)
////playback
(
~c1=Buffer.readChannel(s,,channels:0);
~c2=Buffer.readChannel(s,,channels:1);
);
(
{Out.ar(0,PlayBuf.ar(1,~c1.bufnum,BufRateScale.kr(~c1.bufnum),loop:0))}.play;
{Out.ar(1,PlayBuf.ar(1,~c2.bufnum,BufRateScale.kr(~c2.bufnum),loop:0))}.play;
s.record(numChannels:2,duration:(60*8));
///











//////////////////////////spectral freeze reference https://www.youtube.com/watch?v=L5aBpliR2h4&list=LL&index=25
/*(
(
~fftsize = 1024; ~hop = 0.25; ~win = 0;
~f = Buffer.alloc(s, ~b.duration.calcPVRecSize(~fftsize, ~hop));
//~b.numChannels;
//~f = { Buffer.alloc(s, ~b.duration.calcPVRecSize(~fftsize, ~hop)) } ! 2;
//~f.do(_.plot(minval: 0, maxval: 100));
)

( { var sig, chain, localbuf;
sig = PlayBuf.ar(1, ~b, BufRateScale.kr(~b), doneAction: 2);
localbuf = { LocalBuf.new(~fftsize) } ! 2;
chain = FFT(localbuf, sig, ~hop, ~win);
chain = PV_RecordBuf(chain,~f, run: 1, hop: 0.25, wintype: ~win); 0;
}.play; )


( x = { var sig, chain, localbuf;
localbuf = { LocalBuf.new(~fftsize) } ! 2;
chain = PV_PlayBuf(localbuf, ~f, LFSaw.ar(32,add:0.5).round(1), loop: 1);
sig = IFFT(chain, ~win); }.play; )

x.set(\rate, 0);
x.set(\rate, 1);
x.set(\rate, -2);
x.release(2);
)*/

