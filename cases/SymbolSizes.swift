import SwiftUI
import UIKit

// The frame of each symbol in the body font, and which names exist. Frames only: nothing here reads a symbol's drawing.
let symbols = """
0.circle 1.circle 1.circle.fill 1.fill 10.circle 10.circle.fill 2.circle 2.fill 25.circle 3.circle 3.fill 50.circle
8.circle a.circle a.magnify accessibility action airplane airplane.arrival airplane.departure airplayaudio airplayvideo
airpods airpods.gen3 airpodspro alarm alarm.fill american.football ant antenna.radiowaves.left.and.right
antenna.radiowaves.left.and.right.slash app app.badge app.fill app.gift apple.terminal applelogo applescript appletv
applewatch applewatch.watchface apps.iphone apps.iphone.badge.plus aqi.high aqi.low aqi.medium arcade.stick archivebox
arrow.2.circlepath arrow.2.circlepath.circle arrow.2.squarepath arrow.backward arrow.backward.circle arrow.branch
arrow.clockwise arrow.clockwise.circle.fill arrow.clockwise.heart arrow.clockwise.heart.fill arrow.counterclockwise
arrow.counterclockwise.circle arrow.down arrow.down.app arrow.down.app.fill arrow.down.backward arrow.down.circle
arrow.down.circle.dotted arrow.down.circle.fill arrow.down.doc arrow.down.forward arrow.down.heart arrow.down.left
arrow.down.right arrow.down.right.and.arrow.up.left arrow.down.square arrow.down.to.line arrow.forward
arrow.forward.circle arrow.left arrow.left.and.right arrow.left.arrow.right arrow.left.arrow.right.circle.fill
arrow.left.circle arrow.left.square arrow.left.to.line arrow.merge arrow.right arrow.right.arrow.left
arrow.right.arrow.left.circle arrow.right.circle arrow.right.circle.fill arrow.right.doc.on.clipboard
arrow.right.square arrow.right.to.line arrow.triangle.2.circlepath arrow.triangle.2.circlepath.camera
arrow.triangle.2.circlepath.circle.fill arrow.triangle.2.circlepath.cloud arrow.triangle.2.circlepath.cloud.fill
arrow.triangle.2.circlepath.icloud arrow.triangle.branch arrow.triangle.merge arrow.triangle.pull arrow.triangle.swap
arrow.triangle.turn.up.right.circle arrow.triangle.turn.up.right.diamond arrow.triangle.turn.up.right.diamond.fill
arrow.trianglehead.2.clockwise arrow.trianglehead.2.clockwise.rotate.90 arrow.trianglehead.clockwise
arrow.trianglehead.counterclockwise arrow.turn.down.left arrow.turn.down.right arrow.turn.right.up arrow.turn.up.left
arrow.turn.up.right arrow.up arrow.up.and.down arrow.up.and.down.and.arrow.left.and.right arrow.up.arrow.down
arrow.up.arrow.down.circle arrow.up.arrow.down.circle.fill arrow.up.backward arrow.up.backward.and.arrow.down.forward
arrow.up.bin arrow.up.circle arrow.up.circle.fill arrow.up.doc arrow.up.forward arrow.up.forward.app
arrow.up.forward.square arrow.up.left arrow.up.left.and.arrow.down.right arrow.up.left.and.arrow.down.right.square
arrow.up.left.and.arrow.down.right.square.fill arrow.up.left.and.down.right.and.arrow.up.right.and.down.left
arrow.up.left.square arrow.up.message arrow.up.right arrow.up.right.circle arrow.up.right.circle.fill
arrow.up.right.square arrow.up.square arrow.up.to.line arrow.uturn.backward arrow.uturn.backward.square
arrow.uturn.down arrow.uturn.forward arrow.uturn.left arrow.uturn.right arrow.uturn.up arrowshape.backward
arrowshape.backward.fill arrowshape.bounce.right arrowshape.down arrowshape.forward arrowshape.left arrowshape.right
arrowshape.turn.up.backward arrowshape.turn.up.backward.fill arrowshape.turn.up.forward arrowshape.turn.up.left
arrowshape.turn.up.left.2 arrowshape.turn.up.right arrowshape.up arrowtriangle.backward arrowtriangle.down
arrowtriangle.forward arrowtriangle.forward.fill arrowtriangle.left
arrowtriangle.left.and.line.vertical.and.arrowtriangle.right arrowtriangle.right
arrowtriangle.right.and.line.vertical.and.arrowtriangle.left
arrowtriangle.right.and.line.vertical.and.arrowtriangle.left.fill arrowtriangle.up arrowtriangle.up.fill aspectratio
asterisk atom b.square.fill backpack backward backward.end backward.end.alt backward.end.fill backward.fill
backward.frame backward.frame.fill bag bag.badge.plus bag.fill balloon bandage banknote barcode barcode.viewfinder
barometer baseball basket basket.fill basketball bathtub battery.0 battery.0percent battery.100 battery.100.bolt
battery.100percent battery.100percent.bolt battery.25 battery.25percent battery.50 battery.50percent battery.75
battery.75percent beach.umbrella bed.double bed.double.fill bell bell.and.waves.left.and.right bell.badge
bell.badge.fill bell.fill bell.slash bell.slash.fill bicycle binoculars bird birthday.cake birthday.cake.fill
bitcoinsign bitcoinsign.circle bold bolt bolt.batteryblock bolt.car bolt.fill bolt.heart bolt.horizontal
bolt.horizontal.circle.fill bolt.slash book book.and.wrench book.and.wrench.fill book.closed book.closed.fill book.fill
book.pages book.pages.fill bookmark bookmark.fill bookmark.slash books.vertical books.vertical.fill box.truck brain
brain.head.profile briefcase bubble bubble.left bubble.left.and.bubble.right bubble.left.and.bubble.right.fill
bubble.left.and.exclamationmark.bubble.right bubble.left.and.exclamationmark.bubble.right.fill
bubble.left.and.text.bubble.right bubble.left.fill bubble.middle.bottom bubble.right bubble.right.fill
bubbles.and.sparkles building building.2 building.2.crop.circle building.2.fill building.columns burst burst.fill bus
bus.fill cabinet cable.connector cable.connector.horizontal cable.connector.slash calendar calendar.badge.checkmark
calendar.badge.clock calendar.badge.exclamationmark calendar.badge.minus calendar.badge.plus calendar.circle
calendar.circle.fill calendar.day.timeline.left camera camera.aperture camera.badge.clock camera.badge.ellipsis
camera.circle.fill camera.fill camera.filters camera.metadata camera.metering.center.weighted camera.on.rectangle
camera.rotate camera.shutter.button camera.viewfinder candybarphone capsule capsule.fill captions.bubble car car.2
car.2.fill car.fill car.rear car.side carrot carrot.fill cart cart.badge.minus cart.badge.plus cart.fill case cat
cellularbars centsign chair chair.lounge character character.book.closed character.bubble character.bubble.fill
character.cursor.ibeam chart.bar chart.bar.doc.horizontal chart.bar.doc.horizontal.fill chart.bar.fill
chart.bar.horizontal.page chart.bar.xaxis chart.donut chart.dots.scatter chart.line.downtrend.xyaxis
chart.line.flattrend.xyaxis chart.line.uptrend.xyaxis chart.line.uptrend.xyaxis.circle chart.pie chart.pie.fill
chart.xyaxis.line checklist checklist.checked checkmark checkmark.bubble checkmark.circle checkmark.circle.fill
checkmark.icloud checkmark.rectangle checkmark.seal checkmark.seal.fill checkmark.shield checkmark.shield.fill
checkmark.square checkmark.square.fill chevron.backward chevron.backward.2 chevron.backward.circle chevron.compact.down
chevron.compact.left chevron.compact.right chevron.compact.up chevron.down chevron.down.2 chevron.down.circle
chevron.forward chevron.forward.2 chevron.forward.circle chevron.left chevron.left.2 chevron.left.circle
chevron.left.forwardslash.chevron.right chevron.left.slash.chevron.right chevron.right chevron.right.2
chevron.right.circle chevron.right.circle.fill chevron.up chevron.up.2 chevron.up.chevron.down
chevron.up.chevron.down.circle chevron.up.circle circle circle.badge.checkmark circle.circle circle.dashed
circle.dotted circle.fill circle.grid.2x2 circle.grid.3x3 circle.grid.cross circle.hexagongrid circle.hexagonpath
circle.lefthalf.fill circle.lefthalf.filled circle.righthalf.filled circle.slash circles.hexagongrid
circles.hexagongrid.fill clear clipboard clock clock.arrow.circlepath
clock.arrow.trianglehead.counterclockwise.rotate.90 clock.badge clock.badge.checkmark clock.badge.exclamationmark
clock.badge.questionmark clock.badge.xmark clock.circle clock.fill cloud cloud.bolt cloud.bolt.rain cloud.circle
cloud.drizzle cloud.drizzle.fill cloud.fill cloud.fog cloud.fog.fill cloud.hail cloud.heavyrain cloud.moon
cloud.moon.bolt cloud.moon.fill cloud.moon.rain cloud.rain cloud.rain.fill cloud.sleet cloud.sleet.fill cloud.snow
cloud.snow.fill cloud.sun cloud.sun.bolt cloud.sun.fill cloud.sun.rain cloud.sun.rain.fill comb command computermouse
cone.striped contextualmenu.and.cursorarrow control cpu creditcard creditcard.and.123 creditcard.fill crop crop.rotate
cross cross.case cross.case.fill cross.vial crown crown.fill cube cube.fill cube.transparent cup.and.heat.waves
cup.and.saucer cup.and.saucer.fill curlybraces cursorarrow cursorarrow.click cursorarrow.click.2
cursorarrow.motionlines cursorarrow.rays cursorarrow.slash cylinder cylinder.split.1x2 delete.backward delete.left
delete.right desktopcomputer dial.high dial.low dial.medium dial.min diamond dice dishwasher display display.2 divide
divide.circle.fill doc doc.append doc.badge.arrow.up doc.badge.clock doc.badge.gearshape doc.badge.minus doc.badge.plus
doc.fill doc.on.clipboard doc.on.doc doc.on.doc.fill doc.plaintext doc.questionmark doc.richtext doc.text
doc.text.below.ecg doc.text.fill doc.text.image doc.text.magnifyingglass doc.text.viewfinder doc.viewfinder doc.zipper
dock.rectangle document document.on.clipboard document.on.document dog dollarsign dollarsign.arrow.circlepath
dollarsign.circle dollarsign.circle.fill door.left.hand.closed door.left.hand.open door.right.hand.closed
door.right.hand.open dot.radiowaves.left.and.right dot.radiowaves.right dot.radiowaves.up.forward dot.scope drop
drop.degreesign drop.fill drop.triangle dumbbell dumbbell.fill ear earbuds eject ellipsis ellipsis.bubble
ellipsis.circle ellipsis.message envelope envelope.badge envelope.badge.shield.half.filled envelope.fill envelope.open
equal eraser escape eurosign ev.charger exclamationmark exclamationmark.bubble exclamationmark.circle
exclamationmark.circle.fill exclamationmark.icloud exclamationmark.octagon exclamationmark.octagon.fill
exclamationmark.shield exclamationmark.shield.fill exclamationmark.triangle exclamationmark.triangle.fill externaldrive
eye eye.circle eye.fill eye.slash eye.slash.fill eyebrow eyedropper eyedropper.full eyedropper.halffull eyeglasses eyes
face.dashed face.smiling faceid fan ferry figure figure.2 figure.2.and.child.holdinghands figure.and.child.holdinghands
figure.arms.open figure.basketball figure.child figure.climbing figure.cooldown figure.core.training
figure.cross.training figure.dance figure.fall figure.flexibility figure.golf figure.highintensity.intervaltraining
figure.hiking figure.indoor.cycle figure.mind.and.body figure.mixed.cardio figure.open.water.swim figure.outdoor.cycle
figure.pool.swim figure.roll figure.roll.runningpace figure.rower figure.rowing figure.run figure.run.circle
figure.run.square.stack figure.skating figure.skiing.crosscountry figure.skiing.downhill figure.snowboarding
figure.soccer figure.stairs figure.stand figure.strengthtraining.functional figure.strengthtraining.traditional
figure.tennis figure.volleyball figure.walk figure.wave figure.yoga film film.fill film.stack fireworks fish flag
flag.2.crossed flag.checkered flag.fill flag.slash flame flame.fill flashlight.off flashlight.off.fill flashlight.on
flask flip.horizontal flowchart folder folder.badge.gearshape folder.badge.minus folder.badge.person.crop
folder.badge.plus folder.fill football fork.knife fork.knife.circle fork.knife.circle.fill forward forward.end
forward.end.alt forward.end.fill forward.fill forward.frame forward.frame.fill fossil.shell frying.pan fuelpump
fuelpump.circle.fill fuelpump.fill function functionlist fx gamecontroller gamecontroller.fill gauge gauge.high
gauge.low gauge.medium gauge.with.dots.needle.33percent gauge.with.dots.needle.50percent
gauge.with.dots.needle.67percent gauge.with.dots.needle.bottom.50percent gauge.with.needle gear gearshape gearshape.2
gearshape.2.fill gearshape.fill gift gift.fill giftcard globe globe.americas globe.asia.australia
globe.central.south.asia globe.europe.africa gobackward gobackward.10 gobackward.15 gobackward.30 gobackward.5
goforward goforward.10 goforward.15 goforward.30 goforward.5 graduationcap graduationcap.fill greaterthan guitars
gym.bag hammer hammer.circle.fill hammer.fill hand.draw hand.point.down hand.point.left hand.point.right hand.point.up
hand.point.up.braille hand.point.up.braille.fill hand.point.up.left hand.point.up.left.fill hand.raised
hand.raised.fill hand.raised.slash hand.rays hand.tap hand.tap.fill hand.thumbsdown hand.thumbsup hand.thumbsup.fill
hand.wave hand.wave.fill handbag hands.and.sparkles hands.clap hands.sparkles hanger hare headphones headset heart
heart.circle heart.circle.fill heart.fill heart.slash heart.slash.circle heart.slash.fill heart.text.square
heart.text.square.fill helm hexagon hifispeaker highlighter homepod homepodmini hourglass hourglass.bottomhalf.filled
hourglass.circle hourglass.tophalf.filled house house.fill house.lodge humidity hurricane icloud icloud.and.arrow.down
icloud.and.arrow.up icloud.and.arrow.up.and.arrow.down icloud.and.arrow.up.fill icloud.fill icloud.slash
indianrupeesign infinity info info.circle info.circle.fill internaldrive ipad ipad.and.iphone ipad.landscape iphone
iphone.and.arrow.forward iphone.and.arrow.right.outward iphone.gen1 iphone.gen2 iphone.gen3 iphone.landscape
iphone.radiowaves.left.and.right iphone.slash italic key key.fill key.horizontal key.slash keyboard
keyboard.chevron.compact.down keyboard.chevron.compact.left ladybug ladybug.fill lamp.desk lamp.floor lamp.table
laptopcomputer laptopcomputer.and.iphone largecircle.fill.circle lasso latch.2.case leaf leaf.arrow.circlepath
leaf.arrow.triangle.circlepath leaf.fill lessthan level lifepreserver light.beacon.max lightbulb lightbulb.circle
lightbulb.fill lightbulb.max lightbulb.min lightrail lightswitch.off lightswitch.on line.3.crossed.swirl.circle
line.3.horizontal line.3.horizontal.decrease line.3.horizontal.decrease.circle line.3.horizontal.decrease.circle.fill
line.diagonal line.diagonal.arrow line.horizontal.3 line.horizontal.3.decrease line.horizontal.3.decrease.circle link
link.badge.plus link.circle.fill link.icloud list.bullet list.bullet.below.rectangle list.bullet.circle.fill
list.bullet.clipboard list.bullet.indent list.bullet.rectangle list.bullet.rectangle.portrait list.clipboard list.dash
list.number list.star list.triangle livephoto lizard location location.fill location.fill.viewfinder
location.magnifyingglass location.north location.slash location.square location.viewfinder lock lock.app.dashed
lock.circle.fill lock.fill lock.icloud lock.open lock.rotation lock.shield lock.slash macbook macbook.and.ipad
macbook.and.iphone macwindow macwindow.on.rectangle magazine magnifyingglass magnifyingglass.circle
magnifyingglass.circle.fill mail mail.fill map map.fill mappin mappin.and.ellipse mappin.circle mappin.circle.fill
mappin.slash medal medical.thermometer megaphone megaphone.fill memorychip menubar.dock.rectangle menubar.rectangle
menucard message message.fill metronome mic mic.badge.plus mic.circle mic.fill mic.slash mic.slash.fill microphone
microscope microwave minus minus.circle minus.magnifyingglass minus.plus.batteryblock minus.square moon
moon.circle.fill moon.fill moon.haze moon.stars moon.stars.fill moon.zzz moon.zzz.fill moped motorcycle mountain.2
mouth move.3d movieclapper mug mug.fill multiply multiply.circle multiply.circle.fill multiply.square music.mic
music.note music.note.list music.quarternote.3 network newspaper newspaper.fill no.such.symbol nose nosign note
note.text number number.circle.fill oar.2.crossed octagon opticaldisc opticaldiscdrive option oval oven
paint.bucket.classic paintbrush paintbrush.fill paintbrush.pointed paintbrush.pointed.fill paintpalette
paintpalette.fill paperclip paperclip.circle.fill paperplane paperplane.fill parkingsign parkingsign.circle
parkingsign.circle.fill party.popper pause pause.circle pause.circle.fill pause.fill pause.rectangle pawprint
pawprint.fill pc pencil pencil.and.outline pencil.and.ruler pencil.and.scribble pencil.circle pencil.circle.fill
pencil.line pencil.tip pentagon percent percent.fill person person.2 person.2.circle person.2.crop.square.stack
person.2.fill person.2.wave.2 person.3 person.3.sequence person.and.background.dotted person.badge.clock
person.badge.key person.badge.key.fill person.badge.minus person.badge.plus person.badge.shield.checkmark
person.badge.shield.checkmark.fill person.bust person.circle person.circle.fill person.crop.artframe person.crop.circle
person.crop.circle.badge person.crop.circle.badge.checkmark person.crop.circle.badge.exclamationmark
person.crop.circle.badge.minus person.crop.circle.badge.pencil person.crop.circle.badge.plus
person.crop.circle.badge.questionmark person.crop.circle.badge.xmark person.crop.circle.dashed person.crop.circle.fill
person.crop.rectangle person.crop.rectangle.stack person.crop.square person.fill person.fill.badge.minus
person.fill.badge.plus person.fill.checkmark person.fill.questionmark person.fill.viewfinder person.fill.xmark
person.line.dotted.person person.text.rectangle person.wave.2 person.wave.2.fill personalhotspot phone
phone.arrow.down.left phone.arrow.up.right phone.badge.plus phone.connection phone.down phone.fill photo photo.artframe
photo.badge.checkmark photo.badge.plus photo.circle.fill photo.fill photo.on.rectangle photo.on.rectangle.angled
photo.stack pianokeys pill pill.fill pills pills.fill pin pin.fill pin.slash play play.circle play.circle.fill
play.fill play.rectangle play.rectangle.fill play.rectangle.on.rectangle play.slash play.square play.tv playpause plus
plus.bubble plus.circle plus.circle.fill plus.forwardslash.minus plus.magnifyingglass plus.message plus.rectangle
plus.rectangle.on.rectangle plus.square plus.square.on.square plus.viewfinder plusminus
point.3.connected.trianglepath.dotted point.3.filled.connected.trianglepath.dotted
point.bottomleft.forward.to.point.topright.scurvepath point.topleft.down.curvedto.point.bottomright.up
point.topleft.down.to.point.bottomright.curvepath popcorn power poweroutlet.type.b powerplug powersleep printer
progress.indicator puzzlepiece puzzlepiece.extension qrcode qrcode.viewfinder questionmark questionmark.bubble
questionmark.bubble.fill questionmark.circle questionmark.circle.fill questionmark.square.fill quote.bubble
quote.bubble.fill quote.closing quote.opening radio rainbow rays receipt record.circle rectangle rectangle.3.group
rectangle.and.pencil.and.ellipsis rectangle.and.text.magnifyingglass rectangle.arrowtriangle.2.inward
rectangle.arrowtriangle.2.outward rectangle.compress.vertical rectangle.dashed rectangle.expand.vertical
rectangle.grid.1x2 rectangle.grid.1x3 rectangle.grid.2x2 rectangle.grid.3x2 rectangle.inset.filled
rectangle.on.rectangle rectangle.on.rectangle.angled rectangle.portrait rectangle.portrait.and.arrow.forward
rectangle.portrait.and.arrow.left rectangle.portrait.and.arrow.right rectangle.portrait.and.arrow.right.fill
rectangle.slash rectangle.split.1x2 rectangle.split.2x1 rectangle.split.3x1 rectangle.split.3x3 rectangle.stack
rectangle.stack.badge.plus rectangle.stack.fill rectangle.stack.person.crop refrigerator repeat repeat.1 return
road.lanes robotic.vacuum rosette rotate.3d rotate.left rotate.right rublesign ruler ruler.fill safari safari.fill
sailboat sailboat.circle.fill scalemass scalemass.fill scanner scissors scooter scope screwdriver screwdriver.fill
scribble scribble.variable scroll sdcard seal seal.fill server.rack shield shield.checkered shield.fill
shield.lefthalf.filled shippingbox shippingbox.fill shoe shoeprints shoeprints.fill shower shuffle sidebar.leading
sidebar.left sidebar.right sidebar.squares.left sidebar.trailing signature signpost.right simcard sink skateboard
slider.horizontal.2.square slider.horizontal.3 slider.horizontal.below.rectangle slider.vertical.3 slowmo
smallcircle.circle smallcircle.filled.circle smoke snow snowflake soccerball sofa sos sparkle sparkles sparkles.slash
speaker speaker.1 speaker.2 speaker.3 speaker.fill speaker.minus speaker.plus speaker.slash speaker.slash.circle
speaker.slash.fill speaker.wave.1 speaker.wave.2 speaker.wave.2.fill speaker.wave.3 speaker.wave.3.fill speedometer
sportscourt sportscourt.fill square square.2.stack.3d square.3.layers.3d square.3.stack.3d square.and.arrow.down
square.and.arrow.down.on.square square.and.arrow.up square.and.arrow.up.circle.fill square.and.arrow.up.fill
square.and.arrow.up.on.square square.and.pencil square.dashed square.fill.text.grid.1x2 square.grid.2x2
square.grid.2x2.fill square.grid.3x1.below.line.grid.1x2 square.grid.3x2 square.grid.3x2.fill square.grid.3x3
square.grid.3x3.fill square.grid.4x3.fill square.on.circle square.on.square square.stack square.stack.3d.down.right
square.stack.3d.up square.stack.3d.up.fill square.text.square squares.below.rectangle squareshape star star.bubble
star.fill star.leadinghalf.fill star.leadinghalf.filled star.lefthalf.fill star.slash staroflife staroflife.circle
steeringwheel steeringwheel.circle.fill sterlingsign stethoscope stop stop.circle stop.circle.fill stop.fill stopwatch
stopwatch.fill storefront storefront.fill stove strikethrough studentdesk suit.club suit.diamond suit.heart
suit.heart.fill suit.spade suitcase suitcase.rolling sum sun.and.horizon sun.dust sun.haze sun.haze.fill sun.horizon
sun.max sun.max.circle.fill sun.max.fill sun.min sun.min.fill sun.rain sunglasses sunrise sunrise.fill sunset
sunset.fill surfboard swatchpalette swift switch.2 syringe syringe.fill table.furniture tablecells
tablecells.badge.ellipsis tag tag.fill takeoutbag.and.cup.and.straw target teddybear tennis.racket tennisball tent
terminal testtube testtube.2 text.aligncenter text.alignleft text.alignright text.append text.badge.checkmark
text.badge.plus text.badge.star text.book text.book.closed text.bubble text.bubble.fill text.document text.justify
text.justifyleft text.magnifyingglass text.page text.quote text.viewfinder textformat textformat.123 textformat.abc
textformat.alt textformat.size theatermasks thermometer thermometer.high thermometer.low thermometer.medium
thermometer.snowflake thermometer.sun ticket timer togglepower toilet tornado tortoise touchid train.side.front.car
tram trash trash.circle trash.circle.fill trash.fill tray tray.2 tray.and.arrow.down tray.and.arrow.up
tray.and.arrow.up.fill tray.full tree triangle triangle.fill trophy trophy.fill tropicalstorm truck.box truck.pickup
tshirt tshirt.fill tv tv.music.note uiwindow.split.2x1 umbrella underline universal.access universal.access.circle
video video.circle.fill video.fill video.slash viewfinder viewfinder.circle volleyball wallet.bifold wallet.pass
wand.and.rays wand.and.sparkles wand.and.stars washer water.waves wave.3.forward wave.3.left wave.3.right waveform
waveform.and.magnifyingglass waveform.and.mic waveform.badge.exclamationmark waveform.badge.mic waveform.badge.plus
waveform.circle waveform.circle.fill waveform.path waveform.path.badge.minus waveform.path.badge.plus waveform.path.ecg
waveform.path.ecg.rectangle waveform.path.ecg.rectangle.fill waveform.slash wifi wifi.exclamationmark wifi.router
wifi.slash wind wind.snow wineglass wineglass.fill wonsign wrench wrench.adjustable wrench.and.screwdriver
wrench.and.screwdriver.fill wrench.fill x.squareroot xmark xmark.bin xmark.bubble xmark.circle xmark.circle.fill
xmark.icloud xmark.icloud.fill xmark.octagon xmark.octagon.fill xmark.seal xmark.seal.fill xmark.shield xmark.square
yensign zipper.page
""".split(whereSeparator: \.isWhitespace).map(String.init)

@MainActor enum Printed { static var titles: Set<String> = [] }

/// Prints the size that iOS gives to each child when nobody proposes one.
struct Sizes: Layout {
    let title: String
    let names: [String]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        MainActor.assumeIsolated {
            guard Printed.titles.insert(title).inserted else { return }
            for (name, view) in zip(names, subviews) {
                let size = view.sizeThatFits(.unspecified)
                print(title, name, String(format: "%.2f %.2f", size.width, size.height))
            }
        }
        return CGSize(width: 10, height: 10)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
}

@main struct SymbolSizes: App {
    init() {
        print("missing", symbols.filter { UIImage(systemName: $0) == nil }.joined(separator: " "))
    }
    var body: some Scene {
        WindowGroup {
            VStack {
                Text("Symbols")
                Sizes(title: "body", names: symbols) { ForEach(symbols, id: \.self) { Image(systemName: $0) } }
                    .accessibilityHidden(true)
            }
        }
    }
}
