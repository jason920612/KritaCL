# Getting started with KritaCL

![KritaCL’s English painting workspace with brush controls and the Layers panel](english.png)

Choose **KritaCL → 語言 Language → English** in the Mac menu bar. The interface switches immediately and remembers your choice. Custom names stay as you wrote them. A new layer’s default label follows the interface language. Saving as ORA or KRA records that label as a name, so it stays in its original language when you reopen the file. If you opened a sample in Traditional Chinese, its layers keep their Chinese names.

KritaCL is an independent painting app written in Codelang. It runs on **Apple Silicon Macs with macOS 13 or later**. Get the latest `KritaCL-arm64.zip` from [GitHub Releases](https://github.com/jason920612/KritaCL/releases) and unzip it to find `KritaCL.app`. Apple hasn’t notarized this development build, so macOS may block it.

## Paint one fish and change both streamers

![A scarlet carp and its indigo clone above the lake](kites.png)

Choose **File → Open Clone Layer Example “Carp in the Wind”** or open [kites.ora](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/kites.ora). Paint a white star on **Scarlet**. It appears on **Indigo** in pale green because the clone has its own gradient map mask. Click the overlapping blue squares to drag the clone. Hold Shift to move along one axis. Set X to 65 and Y to 237 to line it up with the strings again.

Use **Layer → Clone, File & Fill Layers** to create a layer. Click its badge to edit it. Try changing the gradient on **Sky**, the spacing on **Dots**, or the solid color on **Lake**. Deleting a clone’s source makes its content transparent. Undo the deletion or choose a new source.

**Sunrise** uses a linked PNG. Download [clouds.png](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/clouds.png) and choose **Relink Image File…** to reconnect it. Use **Reload Linked Image** after changing the image on disk. A failed reload keeps the last good preview. A full ORA stores the preview and filename only. Reopening it requires an explicit relink before reading a file from disk.

Save a **full ORA** to keep editing. Live clone, file and fill layers block direct KRA saves and layered KRA or PSD export. For an independent copy, choose **Convert to Paint Layer**. Krita 5.3.5 ignores the gradient map on Indigo when opening this ORA, so both fish appear red. Share the [composite PNG](kites.png) to preserve both colors. Run `make example-kites` to rebuild the [sample](../examples/kites.cl).

## Color a drawing with a few strokes

![Comet Courier with turquoise hair, a red scarf and a transparent background](courier.png)

Choose **File → Open Colorize Mask Example “Comet Courier”** or open [courier.ora](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/courier.ora). Choose **Layer → Colorize Mask…**, switch to **Source** and leave **Show hints** on. Pick the coral swatch (`#FF7971`), choose **Recolor** and click the short turquoise stroke at the crown. Click **Update preview**. The other turquoise marks, eyes and transparent background stay in place. Set **Gap px** to 0, preview the break at the top of the hair, then restore it to 2.

On your own paint layer, use **Draw** for color, **Clear** for transparent areas and **Erase** to remove a hint. Enable **Remove white paper** for dark lines on white. **Apply** recalculates pending changes. **Cancel** discards the draft. After changing the ink, run **Layer → Update Colorize Mask**.

Each paint layer holds one colorize mask. **Layer → Convert Base Colors to Paint Layer** keeps the hints on a disabled mask. The new layer contains the last calculated colors, before filters and transforms. It sits below transparent ink or uses Multiply above white paper. In the latter case the original white background becomes visible again.

Save a **full ORA project** to keep editable hints. Other apps may discard them. Layered KRA and PSD export are unavailable even if the mask is disabled. Export a merged PNG to share the result. [View the line art, hints and result side by side](ColorizeMasks.md).

## Change the angle of a postcard

![A sunset postcard on an airmail envelope with a pencil and eucalyptus leaves](postcard-small.png)

Choose **File → Open Effect Mask Example “Postcard”** or open [postcard.ora](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/postcard.ora). Select the Postcard layer and choose **Layer → Manage Masks & Selections…**. Disable **Perspective** to straighten the card. Disable **Late afternoon** to see the original colors. Turn both back on and use **Edit Effect…** to compare settings side by side. Press Return to preview a rotation of 4°.

A **Filter Mask…** starts with your selection or the entire layer. Choose **Paint Grayscale** to reveal the filter in white and preserve the input in black. Press Esc to return to the layer. Put the filter below the transform to move the tint with the paper, or above it to keep the tint in place.

Each paint layer can have one active transform and multiple filters. Painting uses source coordinates. Disable the transform to cut, clear a selection or paste into that layer. Disable all transforms before cropping, resizing, rotating or flipping the canvas.

**Save a full ORA project** to keep the effects editable in KritaCL. Other editors may only show the original artwork. Use a merged PNG to share the result. Layered KRA and PSD saves are blocked even for disabled effects. Run `make example-postcard` to rebuild and verify the sample.

## Shape the lighthouse beam

![Last Light, a nine-layer lighthouse scene with a masked beam and a moonlit bay](beacon.png)

Open [beacon.ora](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/beacon.ora) or [beacon.kra](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/beacon.kra), select **燈束 · Beacon** and choose **Layer → Manage Masks & Selections…**.

1. Disable **Cloud shadows** to see the light through the clouds. Enable it again and try **Aperture**. Select **Paint Grayscale** to hide part of the beam with black or reveal it with white. Press **Esc** to return to the layer.
2. Switch the target to the **Lantern** parent group. Toggle **Distance haze** to compare its effect on the group.
3. Switch to **Document · Saved selections**, select **Moon**, click **Load as Selection** and then **Done**. Paint inside the moon and press **⌘D** to deselect. To keep a feathered selection of your own, use **Save Selection…** in the same list.

Each layer, group and the saved selection list can hold up to 256 entries, subject to the project size limit. Rename, duplicate, move, disable or delete individual masks. Enabled masks apply from bottom to top, rounding after each step. Use **⌘Z** to undo an edit. Run `make example-beacon` to rebuild [the artwork](../examples/beacon.cl) and check both editable files against the original composite.

## Paint with MyPaint presets

Open **Brush → MyPaint Brushes…**. Pick **Reeds** and click **Use Brush**. Vary the pressure and speed of a looping stroke to see the width change. Try **ReedsWet** over a boundary between two colors on the same paint layer. The wet brush picks up the underlying pigment.

![Dry ink at two pressures and speeds alongside a wet brush crossing several colors](myb.png)

Download [Reeds-MyPaint.zip](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/Reeds-MyPaint.zip) to try the same brushes in Krita.

Choose **Import .myb…** for a MyPaint v3 JSON preset. Put its optional PNG next to it, for example `Ink.myb` and `Ink_prev.png`. The left thumbnail comes from the file. The right sample is rendered by KritaCL. Check the list of skipped settings before using an imported brush. Import saves the preset immediately. **Cancel** leaves the brush in the library without applying it. **Remove…** removes the library copy and keeps the source files.

KritaCL uses your foreground color and supports 20 settings with pressure, fine speed and gross speed inputs. Tilt, random variation and spectral mixing remain unsupported. The [reference measurements](MyPaintReference.md) compare the two included presets with Krita 5.3.5 on a real paint layer using synthetic tablet input. Run `make compare-myb` to check KritaCL against the recorded values. Run `make package-myb` to create `build/Reeds-MyPaint.zip` with both presets and thumbnails.

## Shade with a looping stroke

Choose **Brush → Natural and Geometric Brushes… → Sketch** and click **Apply**. Draw a few overlapping loops in one stroke. Fine lines connect nearby points to form shadows. Set **Link rate** to 0% to compare the outline. Try **Shape** to close and fill a silhouette when you lift the pen.

![Eight rendered samples from Bristle, Hatching, Sketch, Curve, Dyna, Grid, Shape and Quick](natural.png)

The panel previews three controls per brush. **Restore Example** resets the current tab. **Apply** saves that tab and discards pending edits on other tabs. **Cancel** keeps the previous settings. These are original KritaCL brushes. Importing the corresponding Krita engines from `.kpp` files is still unsupported. Run `make example-natural` to regenerate the [sample strokes](../examples/natural.cl).

## Clone a motif onto another layer

Choose the source layer. Open **Brush → Specialty Brushes…**, select **Clone** and apply. **Option-click** the motif, add a transparent layer and paint at the destination. The first dab sets an offset that persists across strokes. Option-click again on the source layer to reset it.

![Cloning a flower, pushing stripes, magnifying dots, blurring a landscape and painting normals](special.png)

**Push**, **Magnify** and **Blur** work on the active layer. **Normal Map** has a direction dial and a color preview. For the exact preview color, start on a blank layer with full strength and opacity, and turn off the round brush’s dynamics. Choose a regular brush or click **Turn Off Mode** to exit. These modes cover a subset of Krita’s brush engines. [Details and test cases in Chinese](SpecialtyBrushes.md)

## Taper a stroke with the mouse

Press **B** for the round brush. Choose **Brush → Brush Dynamics… → Examples for all outputs… → Round · Speed taper**, then click **Apply**. Draw slowly and speed up near the end. Raise the rightmost **Size** slider to keep a wider tip at high speed.

![Pencil tilt, rotating calligraphy, speed taper and pressure-sensitive airbrush](dynamics.png)

Choose an input for each output and shape the response with five sliders. The examples replace all four curves for the current brush. **Reset All** followed by **Apply** turns them off. These strokes use synthetic input. Physical tablet testing is still pending. [Details and replay instructions in Chinese](BrushDynamics.md)

## Import Krita brushes

Use **Brush → Load Sample Brushes…** to try Tide Ink, Cove Weave and Cove Trail. All three are included. You can also download [tide.kpp](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/tide.kpp) and [cove.bundle](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/cove.bundle) separately. The two Cove brushes share a leaf tip and a woven texture. Try the same stroke with both to compare the spacing.

![The same pressure sweep painted with three imported presets](kpp.png)

Use **Brush → Import Krita Brushes…** for a `.kpp` preset or `.bundle` resource pack. This preview supports a subset of the pixel brush engine. For external tips or textures, include them in the same bundle. Check the results for approximations, missing resources, unsupported engines and duplicates. Import keeps existing brushes with the same name.

Open **Brush → Krita Brush Library…** to preview, select or remove a brush. The library holds up to 256 brushes or 32 MiB of converted settings and masks. Keep your original presets. Run `make example-kpp` to generate samples or `make interop-kpp` to check the presets in a local Krita installation. See the [compatibility and pressure measurements](KritaBrushes.md) in Chinese.

## Save edits back to a KRA

Open a **copy** of [twilight.kra](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/twilight.kra) with **File → Open Layered KRA (Experimental)**. Paint on a layer and press **⌘S** in paint mode. KritaCL can update files written by its current KRA exporter when the original content can be reproduced and all edits can be saved. It writes a temporary file in the same folder, reads it back and checks the layers and masks before replacing the original.

KRA files created or resaved by Krita stay protected. The toolbar shows **Save As…** for these files. If the source or your edits cannot be preserved, the app lists the reasons and offers **Save as ORA…** or **Cancel**. This can happen with a selection, vector artwork, filter layers or animation timing. A successful ORA save redirects future saves to the ORA. Use a different name for a KRA copy to send back to Krita. See the [compatibility table](KRA.md).

## Start a large canvas

Press **⌘N** to choose **A3 Portrait** or **A3 Landscape** for print at 300 ppi, or **8K UHD** for 7680 × 4320 at 72 ppi. Use **⌘S** to keep an editable ORA. Choose 100% or 50% when exporting the entire 8K image. Output is limited to 37,748,736 pixels.

## Take an A4 illustration back to Krita

1. Press **⌘N** and choose **A4 Portrait** or **A4 Landscape** for 2480 × 3508 or 3508 × 2480 pixels at 300 ppi. Select a transparent background to avoid a separate paper layer.
2. Use **File → Open Layered KRA (Experimental)** to edit an existing drawing. Try `aurora-300ppi.kra`. Paint black on the upper layer’s transparency mask to hide part of the aurora. Paint white to reveal it. The landscape stays on its own layer.
3. **Image → Print Size** shows millimetres and both resolution values. Changing ppi preserves every pixel and takes one undo step. The two axes swap on a quarter turn. ORA and layered KRA keep three decimal places. A missing value defaults to 72 ppi.
4. Keep an ORA master with **⌥⇧⌘S**. Use **File → Export KRA Copy (Experimental)** for the return trip and open the copy in Krita. Preserve your original KRA. KritaCL keeps files saved by Krita protected against direct overwrites.

The [A4 test](https://github.com/jason920612/KritaCL/issues/1) covers sRGB RGBA8, two paint layers and one raster transparency mask. In both orientations, the bottom layer occupies all 2,145 tiles. `make interop` checks two native Krita saves, crossing a tile boundary with the brush and mask, undo and redo, every byte of both layers and the mask, layer names, order and both resolution values. Tested with Krita 5.3.5.

## Choose how much history to keep

In **Edit → Undo History…**, enter **50** steps and leave the budget at **480 MiB** to try a longer history. The defaults are 12 steps and 480 MiB. Choose 1–100 steps and 1–4096 MiB. Both limits apply to the combined undo and redo records for paint, layers, masks and canvas changes. The dialog shows the current counts and how many steps a smaller budget would retain. Cancel to keep the current history.

Press **⌘Z** to undo and **⇧⌘Z** to redo. A new edit after undo replaces the redo branch. Selection-only edits have their own 12 steps, and vector edits have 24. A selection moved together with paint and a vector sheet saved with a canvas resize count toward the paint budget.

**A change that cannot fit on its own clears the paint history and cannot be undone.** Save a copy before a major resize or merge. If a redo alone would exceed the budget after an undo, the app drops that redo branch and keeps the undo steps that still fit. The title bar reports either case. The limits persist across documents. Reopening a file starts a fresh history.

## Use a scratch disk

Choose **Image → Memory & Scratch Disk…**. Try **128 MiB** for tile RAM and **1024 MiB** for scratch space. Use **System Temp** or choose a writable folder on a local drive. Click **Apply**. The app can move older undo records and less active layer tiles to disk. Check **Image → Memory Usage** for the current split and transfer counts.

Tile RAM accepts 1–4096 MiB and defaults to 256 MiB. The disk limit accepts 0–16384 MiB and defaults to **0**, which turns swapping off. With swapping enabled, the RAM target applies to stored paint tiles. Composites, native working surfaces, masks, decoding and the interface use additional memory. The undo budget in the Edit menu still counts data moved to disk.

If a write fails or space runs out, increase the limit or change folders and retry the cancelled operation. Keep the drive connected. Changing folders may need space for both copies during transfer. Disabling swap reads the remaining tiles into memory. Scratch files are private and temporary. Save your work separately.

## Check paint and undo memory

Open **Image → Memory Usage** to see how many tiles the active layer uses, how much paint data the layers and history hold, and the app’s total physical footprint. An empty A4 layer starts at 0 of 2,145 tiles. Paint a line and press **⌘Z**. Its tiles now belong to the redo history.

Each nonempty 64 × 64 tile takes 16 KiB. The app also needs memory for masks, composites, native editing buffers and the interface. In a headless test with six blank A4 layers, median process footprint fell from 437.6 to 72.9 MiB. After a corner stroke and eight overlapping strokes it fell from 708.8 to 83.1 MiB. Starting a stroke got faster, while finishing one took longer. See the [measurements and test procedure in Chinese](Tiles.md).

## Paint the sky with a gradient

![Northern Lights with six editable stops in the Traditional Chinese interface](gradient.png)

Choose **File → Open Gradient Example “Northern Lights”**. Drag the turquoise stop up the line to brighten more of the sky. Click **Original** to compare. The lake reflection is a separate layer in this ten-layer example. Use `aurora.ora` to open the project directly.

- Drag with **G** to paint a gradient. Press **⇧G** to preview and edit it. Move either endpoint, drag the line, or click the colour strip to add a stop. Choose from eight presets, six shapes and three spread modes. Each of the 2–12 stops has its own opacity.
- **Tab** cycles through stops. Left and right move a stop, up and down adjust opacity, and Shift multiplies the step by ten. **X** reverses the gradient. **C** changes colour. Delete removes an interior stop.
- **⌘Z** and **⇧⌘Z** navigate up to 32 preview edits. **Esc** cancels the current drag or preview. **Use in Tool** keeps the settings. **Return** paints the result on the current layer as one undoable edit.
- Click **+** in Favorites to store up to four gradients. Shift-click a saved gradient and click again to replace it. Favorites survive cancellation of the preview and are stored with your preferences.

## Shape a Bézier path

Choose **File → Open Bézier Example “Crane at Dawn”**. Drag the blue square on the wing, then move one of its round handles to change the curve. You can also open the release attachment `crane.svg`. Its 94 editable objects include the birds, feathers and waves.

1. Press **J** for the Bézier Pen. Click to make a corner or drag to pull out two handles. Move the pointer to preview the next segment. Press **Return** to finish an open path or click the first node to close it. **Y** toggles a closed shape between fill and outline.
2. Press **M** to edit. Click a node and use the arrow keys to nudge it. **Option-drag** a node to pull out both handles. Drag a handle on its own, or hold **Shift** to mirror it on the other side. Use **Smooth**, **Corner**, **Insert** or **Remove** in the Bézier Path panel. **Extend** continues an open path from its last node.
3. Drag a segment to move the whole shape. In the **Objects** list you can pick an obscured object, duplicate it in place, raise or lower it, or delete it. The **Vector** menu can also send it to the back or bring it to the front.
4. **Esc** cancels a drag. The first anchor is a temporary guide. Once a segment is drawn, each release adds an undo step. **Delete** removes a selected node when the path has more than two. **Shift + Delete** removes the object.

A path holds up to 64 nodes. The sheet holds 128 objects and 24 vector undo steps. Controls lie on integer pixels, so splitting a segment rounds the new points. Each closed shape has a fill or an outline. Duplicate it and press **Y** if you want both.

**⌘S saves only SVG in vector mode.** Use **⌥⇧⌘S** to save the whole project as ORA. ORA and recovery copies preserve editable curves. SVG uses standard cubic paths with additional editing data. KritaCL can reopen its own unmodified SVG files up to 1 MiB. Other apps may rewrite that data or render edges differently. PSD and KRA copies rasterize vectors.

## Try a live filter layer

1. Choose **File → Open Filter Example “Two-Tone Dusk”**. Drag the divider across the sky to compare the original with Duotone. Pick shadow and highlight colors or enter hex values. Reduce opacity to bring back the original colors. In taller windows the luminance chart uses samples from the preview.
2. Press **Tab** to switch sliders. Use the arrow keys to adjust by one step or hold **Shift** for ten. Press **Return** to apply or **Esc** to cancel. Click the blue **ƒx** in the layer list to edit the effect later. The release sample `dusk.ora` starts with Duotone at 82% opacity above eight paint layers.
3. In your own project, select a layer and press **⌥⌘F** or choose **Filters → New Filter Layer…**. An existing selection becomes a paintable mask, including any feathering. The filter changes the composite below it in the same group. Vectors remain above the effect.

Choose from Tone, Invert, Grayscale, Sepia, RGB gains, Threshold, Posterize and Duotone. Animation playback and export apply visible filters above each cel in its group or an enclosing group. Only paint layers count as cels.

**Keep your editable project in ORA.** Other editors may ignore KritaCL filter settings. If a project contains a filter layer, even a hidden one, PSD and KRA export offer a single merged 8-bit copy. The original project stays editable.

## Paint the sunrise through a mask

1. Choose **File → Open Mask Example “Starlit Dawn”**. The eight-layer illustration opens with the transparency mask on **Sky** ready to paint.
2. Click the black **Hide** swatch at the bottom. Brush across the planet to let the dawn colors underneath shine through.
3. Choose the white **Show** swatch and paint back over part of the stroke. The original sky returns. Gray gives you partial transparency.
4. Click **Edit mask** in the bottom bar to inspect the mask in grayscale. Click **Mask solo** to see the whole illustration again.
5. Press **Esc** to return to the paint layer. Click the mask thumbnail or press **⇧⌘M** to edit it again.

To try this on your own artwork, select a paint layer and choose **Layer → Transparency Mask → Add White Mask (Reveal All)**. Use **Manage Masks & Selections…** to add more masks or edit a parent group.

## Move, resize and rotate

![Free Transform with two selected moons](transform.png)

Choose **File → Open Free Transform Example “Moving Moons”**. Drag the two moons at the bottom right toward the rings. Hold **Shift** and pull a corner to enlarge them proportionally. Drag the round handle or outside the box to rotate. Shift snaps rotation to 15° steps.

On your own artwork, press **⌘T** or choose **Edit → Free Transform**. With a selection, the selected paint and its outline move together. Without one, the tool transforms the current paint layer. Transforming the whole layer moves all its masks, including disabled ones. Start in mask editing mode to transform the mask alone.

Click the measurements to enter dimensions, angle and center coordinates. Try **346 × 346 px**, **−21°**, **X 945**, **Y 489.5** in the example. Click **Preview** to keep adjusting. Click **Smooth** to switch to **Nearest** for pixel art. Hold Space and drag to pan, or scroll to zoom.

Press **Return** to apply or **Esc** to cancel. Applying clips anything outside the canvas. **⌘Z** restores both the pixels and selection. If only the selection changed, use **⌥⌘Z**. The preview resamples the original on every change, and recovery copies contain only committed edits.

## Set up your workspace

To keep your experiment, choose **File → Save Full ORA Project As…** before pressing **⌘N** for a new canvas. Choose **View → Panels → Split Left and Right** to put Color and Brush on the left and Layers on the right. Drag a panel’s six-dot handle to reposition it. **Tab** hides and restores the panels.

| To do this | Use |
| --- | --- |
| Paint, erase, or sample a color | **B**, **E**, or **I** |
| Resize the brush | `[` and `]`, or hold **Shift** and drag horizontally |
| Pan and zoom | Hold **Space** and drag, then scroll to zoom |
| Fit the canvas or view at actual size | **0** or **1** |
| Mirror the view to check proportions | **⇧M** |
| Undo or redo a stroke | **⌘Z** or **⇧⌘Z** |

Try **Brush → Airbrush** and hold still to build up color. For a softer transition, paint two colors side by side on the same layer. Choose **Brush → Smudge Brush** and drag across the seam.

Use **Layer → New Paint Layer** for details. Press **⌘J** to duplicate a layer or **⌘G** to put it in a group. Click the eye beside a layer or group to compare versions.

## Soften a selection

Press **A** and trace a shape with the lasso. For a color-based selection, press **W** and click a connected area, or use **⇧W** to include similar colors across the active layer.

Choose **Select → Feather…**, enter **8** pixels and click **Preview**. White areas receive the full stroke, gray areas receive less, and black areas stay untouched. Click **Apply**, press **B** and paint across the edge. **⌥⌘Z** undoes the selection change independently of your brush strokes. Press **⌘D** to deselect.

## Exchange layered PSD files

Press **⌘O** or choose **File → Open Layered PSD…**. Try opening `twilight.psd`, selecting the mask on the 星空 (sky) layer, then painting in black to reveal the light below. Paint in white to bring the stars back.

- For text, smart objects, adjustments or unsupported blend modes, try **File → Open PSD Composite…**. This opens one flattened layer if the PSD contains a real compatibility image.
- Save your editable ORA project first. Choose **File → Export Layered PSD Copy…** to share a copy. Vectors become one paint layer. White paper becomes a separate background layer. Keep your ORA for vectors, high-precision originals, selection and frame timing. Links to another layer’s alpha must be removed or flattened before export.
- KritaCL preserves disabled mask flags. Krita 5.3.5 enables these masks when opening PSD files. Check each mask’s visibility after import. Some macOS thumbnails show brighter translucent areas.

The reader accepts 8-bit RGB PSD v1 files up to 416 MiB with up to 12 paint layers and 12 isolated groups. PSD supports one editable pixel mask per paint layer. Layered PSD export stops if the project has named masks, stacks, group masks or saved selections. Import crops pixels outside the canvas and converts embedded RGB profiles to sRGB. Opacity is rounded to whole percentages. Position locks, editing locks and extra saved channels are omitted. A fourth channel in a layerless file is treated as transparency. Export uses 8-bit sRGB. Interoperability has been tested with Krita 5.3.5. Adobe Photoshop has yet to be tested.

## Try a 100-layer painting

Open [fireflies.ora](https://github.com/jason920612/KritaCL/releases/download/v0.45.0/fireflies.ora) and toggle the eye next to 光簇 09 to hide ten lights on the right. Expand that group and try moving 流螢 90 on its own. Press **⌘Z** to undo. Use `make example-layers` to generate the project and [preview](fireflies.png) locally.

## Save and recover your work

Choose **File → Save Full ORA Project As…** to keep your layers, masks, current selection, vectors and animation settings together. Save explicitly after changing only a selection, since that alone won’t trigger a save prompt. **⌘S** saves ORA in paint mode and SVG in vector mode.

Export a PNG to share. Keep your own ORA master because other editors may drop KritaCL-specific data. Other ORA readers may show the original layers without the masks. Experimental KRA export preserves up to 256 native raster masks in total, including saved selections and group masks, within a 480 MiB expanded mask budget. Save a selection by name before deselecting. KRA copies omit the active selection and animation timing.

KritaCL writes a separate recovery copy about once a minute when you have unsaved edits and aren’t dragging or playing animation. After a crash, launch the app directly, choose **Recover** if prompted and save a new ORA. You can also use **File → Show Recovery Folder**.

## Limits and building from source

Paint layers, filter layers and groups grow with available resources. The [layer tests](../tests/many_layers.cl) cover 100 layers, masks, undo, redo and recovery. Groups may nest up to 128 levels. Use full ORA projects for large stacks. Layered PSD and KRA copies still accept up to 12 paint layers and 12 groups. A rasterized vector sheet uses one of those layers. The app checks these limits before you pick an export destination.

The timeline has page arrows for more than 12 cels. GIF and APNG limits depend on the canvas size and decoding budget. Both formats have round-trip tests with 100 small cels. ORA uses up to 2 MiB for `stack.xml` and up to 1 GiB for staging tile directories and nonempty pixel tiles. ORA and KRA allow 576 MiB of regular members and up to 640 MiB including masks. Both stored and expanded data must fit. The 480 MiB staging limit for layered KRA and PSD can reduce the layer count to three at 8K. PSD export also checks the uncompressed channels and merged image against a 416 MiB budget.

GIF and APNG are limited to 256 MiB each and up to six frames at A3 or three at 8K. Some other Mac apps cannot play an 8K GIF.

Each side can be up to 7,680 pixels. The total area cannot exceed 33,177,600 pixels. Run `make bench-large` to measure [4K, A3 and 8K](LargeCanvas.md) in separate processes. The test checks brushes, selection, masks, undo, rotation, cropping, scaling and the corners of the reopened ORA and PNG.

Run `make bench-swap` to compare 73 states at three RAM budgets. `make bench-swap-a4` adds a layered A4 workload. Run `make bench-history` to measure 100 strokes, undo and redo on A4. Run `make bench` for the full set of memory and brush timings. With the v0.30.0 commit available locally, `make bench-compare` alternates three runs of each engine and `make compare-tiles` compares the complete pixel output at 27 checkpoints.

With Apple’s Command Line Tools installed, run these commands from the repository root.

```sh
make
make toolchain-version
make check
```

The build uses [Codelang 1.387](https://github.com/jason920612/codelang/tree/4d83712acfd23244d9fcd08a665ed6069121eae9). The first build verifies two intermediate compilers, including 1.381, then rebuilds the new Mac runtime with 1.387 and checks the upstream digest. Run `make check-toolchain` to test the compiler limits, [heap ownership transfer](../toolchain/heap.cl) and [integer vector evaluation order](../toolchain/lanes.cl). The app builds at `build/KritaCL.app`. See the [project README in Traditional Chinese](../README.md) for format limits, build verification and tests.
