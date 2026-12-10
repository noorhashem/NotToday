import SwiftUI

/// Exact 90-shape pixel-art shop aisle background exported directly from Figma
/// nodes `12:12` (Light) and `12:149` (Dark) in a `354 x 389.39` coordinate space.
struct PixelShopAisleView: View {
    @Environment(\.colorScheme) private var colorScheme

    private struct AisleShape {
        let points: [(CGFloat, CGFloat)]
        let lightHex: UInt32
        let lightOpacity: Double
        let darkHex: UInt32
        let darkOpacity: Double
    }

    private static let shapes: [AisleShape] = [
        AisleShape(points: [(0.00, 0.00), (354.00, 0.00), (354.00, 252.22), (0.00, 252.22)], lightHex: 0xF0ECF6, lightOpacity: 1.0, darkHex: 0x1F1F26, darkOpacity: 1.0),
        AisleShape(points: [(0.00, 0.00), (354.00, 0.00), (354.00, 30.97), (0.00, 30.97)], lightHex: 0xDCD8E2, lightOpacity: 1.0, darkHex: 0x131319, darkOpacity: 1.0),
        AisleShape(points: [(75.23, 8.85), (132.75, 8.85), (132.75, 17.70), (75.23, 17.70)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xC1C1FF, darkOpacity: 1.0),
        AisleShape(points: [(221.25, 8.85), (278.77, 8.85), (278.77, 17.70), (221.25, 17.70)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xC1C1FF, darkOpacity: 1.0),
        AisleShape(points: [(79.65, 17.70), (128.33, 17.70), (128.33, 19.91), (79.65, 19.91)], lightHex: 0xFFBC42, lightOpacity: 0.65, darkHex: 0xFFBC42, darkOpacity: 0.55),
        AisleShape(points: [(225.67, 17.70), (274.35, 17.70), (274.35, 19.91), (225.67, 19.91)], lightHex: 0xFFBC42, lightOpacity: 0.65, darkHex: 0xFFBC42, darkOpacity: 0.55),
        AisleShape(points: [(141.60, 0.00), (146.03, 0.00), (146.03, 30.97), (141.60, 30.97)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(207.97, 0.00), (212.40, 0.00), (212.40, 30.97), (207.97, 30.97)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(128.33, 28.76), (225.67, 28.76), (225.67, 59.74), (128.33, 59.74)], lightHex: 0x4546B4, lightOpacity: 1.0, darkHex: 0x5E60CE, darkOpacity: 1.0),
        AisleShape(points: [(132.75, 33.19), (221.25, 33.19), (221.25, 55.31), (132.75, 55.31)], lightHex: 0x5E60CE, lightOpacity: 1.0, darkHex: 0x4546B4, darkOpacity: 1.0),
        AisleShape(points: [(143.81, 39.82), (152.66, 39.82), (152.66, 48.67), (143.81, 48.67)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xF1EEFF, darkOpacity: 1.0),
        AisleShape(points: [(157.09, 39.82), (161.51, 39.82), (161.51, 48.67), (157.09, 48.67)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xF1EEFF, darkOpacity: 1.0),
        AisleShape(points: [(165.94, 39.82), (174.79, 39.82), (174.79, 48.67), (165.94, 48.67)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xF1EEFF, darkOpacity: 1.0),
        AisleShape(points: [(179.21, 39.82), (185.85, 39.82), (185.85, 48.67), (179.21, 48.67)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xF1EEFF, darkOpacity: 1.0),
        AisleShape(points: [(190.28, 39.82), (199.12, 39.82), (199.12, 48.67), (190.28, 48.67)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xF1EEFF, darkOpacity: 1.0),
        AisleShape(points: [(203.55, 39.82), (210.19, 39.82), (210.19, 48.67), (203.55, 48.67)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(119.48, 75.22), (234.52, 75.22), (234.52, 252.22), (119.48, 252.22)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(123.90, 79.65), (230.10, 79.65), (230.10, 247.79), (123.90, 247.79)], lightHex: 0xFCF8FF, lightOpacity: 1.0, darkHex: 0x1B1B22, darkOpacity: 1.0),
        AisleShape(points: [(137.18, 92.92), (216.82, 92.92), (216.82, 119.47), (137.18, 119.47)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(146.03, 101.77), (181.43, 101.77), (181.43, 106.20), (146.03, 106.20)], lightHex: 0x714D00, lightOpacity: 1.0, darkHex: 0x432C00, darkOpacity: 1.0),
        AisleShape(points: [(146.03, 108.41), (199.12, 108.41), (199.12, 112.83), (146.03, 112.83)], lightHex: 0x714D00, lightOpacity: 1.0, darkHex: 0x432C00, darkOpacity: 1.0),
        AisleShape(points: [(132.75, 159.30), (221.25, 159.30), (221.25, 165.93), (132.75, 165.93)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(141.60, 137.17), (159.30, 137.17), (159.30, 159.30), (141.60, 159.30)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(168.15, 132.75), (185.85, 132.75), (185.85, 159.30), (168.15, 159.30)], lightHex: 0x5E60CE, lightOpacity: 1.0, darkHex: 0xC1C1FF, darkOpacity: 1.0),
        AisleShape(points: [(194.70, 141.60), (212.40, 141.60), (212.40, 159.30), (194.70, 159.30)], lightHex: 0x218380, lightOpacity: 1.0, darkHex: 0x7DD5D1, darkOpacity: 1.0),
        AisleShape(points: [(132.75, 203.54), (221.25, 203.54), (221.25, 210.18), (132.75, 210.18)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(143.81, 179.21), (165.94, 179.21), (165.94, 203.54), (143.81, 203.54)], lightHex: 0xF472B6, lightOpacity: 1.0, darkHex: 0xF472B6, darkOpacity: 1.0),
        AisleShape(points: [(174.79, 183.63), (205.76, 183.63), (205.76, 203.54), (174.79, 203.54)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(0.00, 35.40), (119.48, 70.80), (119.48, 252.22), (0.00, 292.04)], lightHex: 0xEAE7F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(0.00, 35.40), (8.85, 35.40), (8.85, 292.04), (0.00, 292.04)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(112.84, 70.80), (119.48, 70.80), (119.48, 252.22), (112.84, 252.22)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(0.00, 92.92), (115.05, 106.20), (115.05, 112.83), (0.00, 101.77)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(17.70, 68.59), (48.68, 68.59), (48.68, 88.50), (17.70, 88.50)], lightHex: 0x5E60CE, lightOpacity: 1.0, darkHex: 0xC1C1FF, darkOpacity: 1.0),
        AisleShape(points: [(13.28, 81.86), (53.10, 81.86), (53.10, 90.71), (13.28, 90.71)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xE4E1EB, darkOpacity: 1.0),
        AisleShape(points: [(22.13, 75.22), (35.40, 75.22), (35.40, 79.65), (22.13, 79.65)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(26.55, 97.35), (39.83, 97.35), (39.83, 103.98), (26.55, 103.98)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(66.38, 77.44), (86.29, 77.44), (86.29, 99.56), (66.38, 99.56)], lightHex: 0x218380, lightOpacity: 1.0, darkHex: 0x7DD5D1, darkOpacity: 1.0),
        AisleShape(points: [(64.17, 73.01), (88.50, 73.01), (88.50, 77.44), (64.17, 77.44)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xE4E1EB, darkOpacity: 1.0),
        AisleShape(points: [(73.02, 64.16), (77.44, 64.16), (77.44, 70.80), (73.02, 70.80)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x918F9E, darkOpacity: 1.0),
        AisleShape(points: [(81.86, 66.37), (86.29, 66.37), (86.29, 70.80), (81.86, 70.80)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x918F9E, darkOpacity: 1.0),
        AisleShape(points: [(0.00, 154.87), (115.05, 154.87), (115.05, 161.51), (0.00, 163.72)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(17.70, 119.47), (44.25, 119.47), (44.25, 126.11), (17.70, 126.11)], lightHex: 0x4546B4, lightOpacity: 1.0, darkHex: 0xC1C1FF, darkOpacity: 1.0),
        AisleShape(points: [(13.28, 126.11), (22.13, 126.11), (22.13, 146.02), (13.28, 146.02)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(39.83, 126.11), (48.68, 126.11), (48.68, 146.02), (39.83, 146.02)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(22.13, 157.08), (35.40, 157.08), (35.40, 163.72), (22.13, 163.72)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(59.74, 128.32), (95.14, 128.32), (95.14, 146.02), (59.74, 146.02)], lightHex: 0x303037, lightOpacity: 1.0, darkHex: 0x131319, darkOpacity: 1.0),
        AisleShape(points: [(64.17, 134.96), (73.02, 134.96), (73.02, 139.38), (64.17, 139.38)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(84.08, 132.75), (88.50, 132.75), (88.50, 137.17), (84.08, 137.17)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(88.50, 137.17), (92.93, 137.17), (92.93, 141.60), (88.50, 141.60)], lightHex: 0xF472B6, lightOpacity: 1.0, darkHex: 0xF472B6, darkOpacity: 1.0),
        AisleShape(points: [(70.80, 157.08), (84.08, 157.08), (84.08, 163.72), (70.80, 163.72)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(0.00, 216.82), (115.05, 203.54), (115.05, 210.18), (0.00, 225.67)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(17.70, 181.42), (48.68, 181.42), (48.68, 210.18), (17.70, 210.18)], lightHex: 0xF472B6, lightOpacity: 1.0, darkHex: 0xF472B6, darkOpacity: 1.0),
        AisleShape(points: [(30.98, 181.42), (35.40, 181.42), (35.40, 210.18), (30.98, 210.18)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(17.70, 192.48), (48.68, 192.48), (48.68, 196.91), (17.70, 196.91)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(61.95, 177.00), (88.50, 177.00), (88.50, 207.97), (61.95, 207.97)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(68.59, 183.63), (81.86, 183.63), (81.86, 196.91), (68.59, 196.91)], lightHex: 0xBA1A1A, lightOpacity: 1.0, darkHex: 0xBA1A1A, darkOpacity: 1.0),
        AisleShape(points: [(354.00, 35.40), (234.52, 70.80), (234.52, 252.22), (354.00, 292.04)], lightHex: 0xEAE7F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(345.15, 35.40), (354.00, 35.40), (354.00, 292.04), (345.15, 292.04)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(234.52, 70.80), (241.16, 70.80), (241.16, 252.22), (234.52, 252.22)], lightHex: 0xC7C5D5, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(354.00, 92.92), (238.95, 106.20), (238.95, 112.83), (354.00, 101.77)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(254.44, 75.22), (280.99, 75.22), (280.99, 101.77), (254.44, 101.77)], lightHex: 0x22C55E, lightOpacity: 1.0, darkHex: 0x22C55E, darkOpacity: 1.0),
        AisleShape(points: [(261.07, 66.37), (274.35, 66.37), (274.35, 75.22), (261.07, 75.22)], lightHex: 0x218380, lightOpacity: 1.0, darkHex: 0x7DD5D1, darkOpacity: 1.0),
        AisleShape(points: [(261.07, 103.98), (274.35, 103.98), (274.35, 110.62), (261.07, 110.62)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(298.68, 77.44), (329.66, 77.44), (329.66, 92.92), (298.68, 92.92)], lightHex: 0x5E60CE, lightOpacity: 1.0, darkHex: 0xC1C1FF, darkOpacity: 1.0),
        AisleShape(points: [(292.05, 88.50), (331.87, 88.50), (331.87, 95.14), (292.05, 95.14)], lightHex: 0x4546B4, lightOpacity: 1.0, darkHex: 0x5E60CE, darkOpacity: 1.0),
        AisleShape(points: [(354.00, 154.87), (238.95, 154.87), (238.95, 161.51), (354.00, 163.72)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(250.01, 130.53), (265.50, 130.53), (265.50, 141.60), (250.01, 141.60)], lightHex: 0x1B1B22, lightOpacity: 1.0, darkHex: 0x0E0E14, darkOpacity: 1.0),
        AisleShape(points: [(272.13, 130.53), (287.62, 130.53), (287.62, 141.60), (272.13, 141.60)], lightHex: 0x1B1B22, lightOpacity: 1.0, darkHex: 0x0E0E14, darkOpacity: 1.0),
        AisleShape(points: [(265.50, 132.75), (272.13, 132.75), (272.13, 137.17), (265.50, 137.17)], lightHex: 0x1B1B22, lightOpacity: 1.0, darkHex: 0x0E0E14, darkOpacity: 1.0),
        AisleShape(points: [(254.44, 132.75), (258.86, 132.75), (258.86, 134.96), (254.44, 134.96)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(276.56, 132.75), (280.99, 132.75), (280.99, 134.96), (276.56, 134.96)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(261.07, 157.08), (274.35, 157.08), (274.35, 163.72), (261.07, 163.72)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(303.11, 123.90), (325.23, 123.90), (325.23, 150.45), (303.11, 150.45)], lightHex: 0x73D2DE, lightOpacity: 1.0, darkHex: 0x73D2DE, darkOpacity: 1.0),
        AisleShape(points: [(309.75, 117.26), (318.60, 117.26), (318.60, 123.90), (309.75, 123.90)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(307.53, 157.08), (320.81, 157.08), (320.81, 163.72), (307.53, 163.72)], lightHex: 0xFFBC42, lightOpacity: 1.0, darkHex: 0xFFBC42, darkOpacity: 1.0),
        AisleShape(points: [(354.00, 216.82), (238.95, 203.54), (238.95, 210.18), (354.00, 225.67)], lightHex: 0x777684, lightOpacity: 1.0, darkHex: 0x464553, darkOpacity: 1.0),
        AisleShape(points: [(252.22, 177.00), (278.77, 177.00), (278.77, 207.97), (252.22, 207.97)], lightHex: 0x5E60CE, lightOpacity: 1.0, darkHex: 0x5E60CE, darkOpacity: 1.0),
        AisleShape(points: [(258.86, 183.63), (272.13, 183.63), (272.13, 194.69), (258.86, 194.69)], lightHex: 0xFFFFFF, lightOpacity: 1.0, darkHex: 0xE4E1EB, darkOpacity: 1.0),
        AisleShape(points: [(292.05, 183.63), (307.53, 183.63), (307.53, 207.97), (292.05, 207.97)], lightHex: 0xBA1A1A, lightOpacity: 1.0, darkHex: 0xBA1A1A, darkOpacity: 1.0),
        AisleShape(points: [(314.17, 185.84), (329.66, 185.84), (329.66, 207.97), (314.17, 207.97)], lightHex: 0x218380, lightOpacity: 1.0, darkHex: 0x7DD5D1, darkOpacity: 1.0),
        AisleShape(points: [(119.48, 252.22), (234.52, 252.22), (354.00, 292.04), (354.00, 389.39), (0.00, 389.39), (0.00, 292.04)], lightHex: 0xF5F2FC, lightOpacity: 1.0, darkHex: 0x1B1B22, darkOpacity: 1.0),
        AisleShape(points: [(119.48, 252.22), (177.00, 252.22), (177.00, 389.39), (0.00, 389.39), (0.00, 292.04)], lightHex: 0xEAE7F1, lightOpacity: 0.55, darkHex: 0x2A2931, darkOpacity: 0.5),
        AisleShape(points: [(66.38, 300.89), (110.63, 300.89), (110.63, 318.59), (66.38, 318.59)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(243.37, 300.89), (287.62, 300.89), (287.62, 318.59), (243.37, 318.59)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(115.05, 331.87), (168.15, 331.87), (168.15, 353.99), (115.05, 353.99)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(185.85, 331.87), (238.95, 331.87), (238.95, 353.99), (185.85, 353.99)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(22.13, 345.14), (75.23, 345.14), (75.23, 371.69), (22.13, 371.69)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(278.77, 345.14), (331.87, 345.14), (331.87, 371.69), (278.77, 371.69)], lightHex: 0xE3E0F1, lightOpacity: 1.0, darkHex: 0x2A2931, darkOpacity: 1.0),
        AisleShape(points: [(141.60, 345.14), (212.40, 345.14), (212.40, 356.20), (141.60, 356.20)], lightHex: 0xC7C5D5, lightOpacity: 0.85, darkHex: 0x0E0E14, darkOpacity: 0.85),
        AisleShape(points: [(150.45, 342.93), (203.55, 342.93), (203.55, 358.42), (150.45, 358.42)], lightHex: 0xC7C5D5, lightOpacity: 0.5, darkHex: 0x0E0E14, darkOpacity: 0.55),
    ]

    var body: some View {
        let isDark = colorScheme == .dark
        Canvas { context, size in
            let scaleX = size.width / 354.0
            let scaleY = size.height / 389.39

            for shape in Self.shapes {
                guard let first = shape.points.first else { continue }
                var path = Path()
                path.move(to: CGPoint(x: first.0 * scaleX, y: first.1 * scaleY))
                for pt in shape.points.dropFirst() {
                    path.addLine(to: CGPoint(x: pt.0 * scaleX, y: pt.1 * scaleY))
                }
                path.closeSubpath()

                let hex = isDark ? shape.darkHex : shape.lightHex
                let opacity = isDark ? shape.darkOpacity : shape.lightOpacity
                context.fill(path, with: .color(Color(hex: hex, alpha: opacity)))
            }
        }
        .accessibilityHidden(true)
    }
}
