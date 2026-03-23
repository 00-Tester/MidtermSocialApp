// PLACEHOLDERS - All the fake data (usernames, captions, pictures) for the app
// Change stuff here to change what appears on screen
// =============================================================================

class Placeholders {
  // The app name at the top (MARVELSTAGRAM)
  static const String appName = 'MARVELSTAGRAM';

  // The list of posts you see in the feed
  static const List<FeedPostPlaceholder> feedPosts = [
    FeedPostPlaceholder(
      id: '1',
      username: 'romanoffthebw',
      avatarUrl: 'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wCEAAkGBxISEhISEhIVFRUXGBUXFRUVFRUWFRcVFRcXFhUXFRUYHSggGBolGxUVITEhJSkrLi4uFx8zODMtNygtLisBCgoKDg0OGhAQFy0lHx0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLf/AABEIAOAA4QMBIgACEQEDEQH/xAAbAAACAwEBAQAAAAAAAAAAAAADBAECBQYAB//EADsQAAEDAgMGAwcDAwQCAwAAAAEAAhEDBCExQQUSIlFhcTKBkQYTQqGxwfAj0eEUUvFicpLCorIVJDP/xAAZAQADAQEBAAAAAAAAAAAAAAAAAQIDBAX/xAAiEQEBAAIDAQEAAQUAAAAAAAAAAQIRAyFBMRJRBBMiYYH/2gAMAwEAAhEDEQA/AOHsNOyVuvGmrHRK3njWc+svDdE4FIs8anfICrS8SNAzVQqWaJVQ6eaIFnjFXoaqHOVqOqNFsD4ij08kA+IozDgmEPbGaYoJd7iU5bUjhz5JXqHjN0N9OXclo0rLdbM/KFNGmGmXZ6AZnuUPa+1GsYch859VzZc3eo68P6f2su8u2MJJzV7Hb1MfCD3cR9AuQu7gvcTKpSYSQBmtf7ds7pzLHG9R9AdtFtbBjAHH/W/Duclzu0LyrScW7wP+3iHaU7sz3NANdXqE67jQDlGn3Kz/AGh20K54KW4BqTLj5Qs+PGy9fGmdlnbQ2ZtenHHTM6lpcPv9lqXNxSc0lhcM8HCR/wAguHs6hn4j2du/ZbDqrI4i4eRj1IaqzllTMcMp8adm8TgQUe8yXIVnlhlritKy2jLRvHWMVrP5c2fHr43bNVvdFXZ9drsnA9jKte6J+svBLZ2CFdZqkqhKek7NUECt4keigVvElPp34vKlUlSmStnolrzxpi0OSBd+NL1XiPcEobBxJ1uSUHiRKBaqGzNErKtEYogVJxhGo6oL/EjUtUyBPiKKxshC3Zenrelhhzj9ylbqHJsKnSMEx2Hyn6+i1iBRpgnF5yH3/OSNYW7Q0vfgG4DmdQO+fql65L5qHyGgH4FycvJb07OLik7rMr3REknHX9uy5jaVw6o6ScNB05wtfaj8BHxYxyHVYr24kDIDHv8A5hXw4ydtc7uaKub/AAppuIy80Ut8XRAK6p25718Mf1RblE6u8RJ7nAR0S7qkyTieqq5QnIm2p3jzVqdQgyCfVDRKbox107opSm6lCru7xG6zSSGz2GG93SW8jg78lxe52EYzhrOB6IL2QlFXY9hcmm9r+WfYro//AJWnUgA4xOOHzXKsChGk2bjuaVMOEg+ipUpwub2bemmRiY1AXSF4dB5qd9s8+P8AJiigVfEjU3IDjLkeovwxu9F5WXkyZ1GoW5KjzJlWpUyYUPZBgoM0MkpqmylNUp9PwU1MIUUc1VwIV6OaZBP8SK05oVTxIrRmlBRab/vPaP8APotXY1vvcMYzHlg0/wDb1WNTBxPkO8T9Auv2HShlR0YjgB6uJLj9Vly5ajbhx3VLqlvDdGUw3qcZPrgk9ogBrmjKYH+1uC0HPEud/YP/ACwA+pWB7SXm6ABgY9B8R+S5JN12sK9dvPPQf4H1WTlvdv2KK+t+mTOLj9yfukWPme668MNItUJxjuqtVqrYK8Mp7/ZbsfQivKSMVCaK8FJUgKzWI2qY1VoVxSJRaVLJWuBOA00U/rtf41OyzhAheptRPdElHp0CMfzn+6LSmPZcPgrobPaLX4Yg8isFjJ4jzlUDTmjoXHbsSVVmYS9hWa6AT0j7prdgpSubPD8moUqV5NJO1+FDuvEiW2TUO58SXp+CHJLs8SLvwh0/EE9EtcaL1LNeuMwopjFKAOp4kxS1VXkclajmUAW18XaSf/Y/Rvquw2fR3KALvFJcehImPn8lz2xrKXy7LM9lvU7n3g92OpPKJxP281yc2XenbwY9bL1y2nTLnGMd4+UQB6BfP9uXxqkkZYSenIea6D2svt47sgNxPlqY1XJ3tTDdAjpyGk9UcOPe2uVLVHcIHLD7/cqtvmVZ7cAvW7cus/ZdfjL1a7bh2+hxQmDhd5fOUe5PD5BDY3g7n6ApS9Cz/IuvAKwCsFe0/lCJTCoAjMCm1rjDFFsk9kRlNTZhOtprMsvqlvaynH7NkIlrSWvQopWlI5CpYluChtIGR+YLsnWQOYXKbRZ7uq5uiNrgWzQWuPWMex/lbTTis+xAcVpEYq8b25/6jUMyvKi8qcxe2yaqXPiV7fJqpceJHp+IcCoZmEarkg08wnsnrjMKaZgqLnMKaWaUCW7pIBMfNOWltvOjSMTIPoQl7OwfVe7dyaJJMwMYEn8yTla4az9NhkDGo/nhg0ctcP3Cy5OTU1Prfi4v13fhi5vRTbDM/wBtewKZt64pW5e44vEk67oEj5mfNci6795UE5Ex0gQThqNOslH9o74ub3kDoAQI+ZWE4+5v11718Y9W9NR5e7M5DQCZjtkhFs8RQKKYqHDpC6bNXpON2C9S0RHM5dB/KrT5lS12M+iofVrp2B7/AECq8w0Dl9T/AAqVtAqucnJ0jK9vBFZTwPZCYE6w8PU/QfyllV4BU6eqvbsn86qzRgQmralAAOcT21/OyzuTTSLYfZatFizbVhjzW1bUkRlfpi1prZt6WCQt6a1rZqAsKS+f+17ouXN/0t+a+jkL5T7QV/eXNZ2m9ujs3h+yrCdlad2FiXcow9VsuzWV7O0SGk8/p+StQ+JVjO3Pz3wx7rqvIihNizKFWIUVHyZVGiQFMZJgxWyQmZhFr5INMYhKfR4M6NQq0s1FQpnZdEPqsYcnOAPYkSneoJ3dNRrXtpimzB1QguiYAdJaD2aJPQdVh7XoQBSYTMEvMYxMOcepIjsF297SDXugf3GepIEfJo8lytRocyvVLcXSPJogRyXB+t3b1McdTTAoU2tOHw4A9Ty64pe4xpRq0kHzg/b5q9aruljB1d3IxJ+UeqrXbBqN/ukj88j6ron81mz6DcfVS88I/MlNMQJ7AfQlCrHILX7UzqIlWH53QgVLiq0Jk8TJXm9FVrVJKaP91cJikZSrQnKJhRk1wN0qacoU5BJ1Q7MSmruGtnOMljra9gstCYDXQnaVGtTEkhzdYWA+pWbxtcSMD1MmIhdRY7TLD7usxzXggEHdIIndJa5uBgrT86jH9brW2U5tTI48tVsijC5UUXNrB1MwJ+S6ylU4QSkYFw/dBPIE+mK+U7Ns3VnfNx7r6Tt29pmjVa143i1zQBnJBC5izt/dsDQI59+qc38guUx7ojaYYA1uQXmZhWLCVVgxCudOHK3K7Ory8vJBn2+QVa/iV6GQVK+afp+LXGSpSzCKSNVRmYT0Qd3mE9st27UpkZyCPWEheZhOWNTdc13IgpX4c+x2u06gcHARiOHvj/C5C7tKhY4DIgnDQ6j1BWxs26loaTMOiT3wRaY3XkDFrjkdJ5HzXDZca9HHKXHb5xtKi+nUA1EE+ZLo7QcVLGy4T09IiflPkut9rLFrnFzfi4SRlIBBHQrAqW4bLv7WBs9SSt/7ks0n897ZT28XRqSqGUavWmY54pUlb4xGeXi0pihTnUd0qj0akBVlEY3sw+gOcoDmobqpOquzmp1Y0llWbKZoU1WmMcQnKA5KLV70ds25D881uC0DmwQkNn0V0NszBRIVrKp7J3dARyP2S+1Xhkkhu9ugAAZRP7/Jbl1cwMAuVv37xM4q9oTse+dvw45rd21tsNcWFrvdN3WueA6N5zQ6JHQhcpb4PB6p/b7t4sZiA4Co7kTG5lz4Y8wl16erfh+m+m4AsZA0JJJPUTovPQrSgxjG7mIjmiFwOSrFzc25lqraoQzRjmhDMKmV+G1CqvIBOjkFStmiUsmoVxmj0/EvcvUswvXAwUW+iey0pe5hHo/ZAvswj0fsiAa2ud0xz/P39V0TOE03EyOGfI4fnVIeyezm1n153t5gYWREYkzP/FvzXtq1i7hZEiWnGCI5kLDlncunVwfPpHabCzfDuJrjvA6RoQeeXosKtUp7pG8cdCc1pXlUsZuPfv8AlgO3Vc1cgOMNB54nJZ4Y7rqt1Anhk8KDVp44IjKBnVULeeK6p16xvfijKa9UGicoBoEnyVBTkyUfofjrRdlAnJP29qYk4AanJDFaDgPNXLnO4SchMaDy5qbbVSTFDzjhknbNKMppu3EKUt20K1WPMYZrFs3LVtzkkb18wwSuPubiXEBdl7RsP9M7c8UaZxquQs7Alu9pzOA9SmWtopc1obVBdSY7lvNJ7gEfQodO1OGR7YhbjLE/09RxyaJ8xiPzqg505Owv3UzuO5rfomRKxNu2u6WuGuAPzA8svRauyBvUmuHbzCN6/wCo5Mf3js2c0MZojs0Nua0cd+GIK8iryAzKT4iVSs6TgqE4BQCnoDXWSi30U3eSi20RAmvTBzRKIVKhRKGaZNipdusGCrR8VRtHeDoLSd1zsBEgcR15Lj7q/rOfUe124XuLjutbPFjuzmQur9px/wDVoH/RT+i48kKtSxctgTr90Q/H5T9kAXUZNw11wz8lN00QkqL91wJyBE9tVP4jWcmVdBSsy5nvag3R8LBMnqSs2vTJdy5BaVXbHvDLRnk06fv5KjaO40uceJ30yH1WHcrpx1YzXsOAGZ/PRWe3JrfXmeau8kmBm75BXIDMBnl2VbNG4GAQAXY4nIdf2VqVHcEnM4yjWFHeIJyHzRNpVOKIU7u9HdSAtKMwwhUQmKVIkpsj9oVpWriSEvZW2Uot7de7kMbJGfXnCSmnc1QcJSFns/ffBP6eZbp5clntvicXYLZsHtgkEjmZyAxmEH+a529qUreq9rGlxBx4oE+nVMVLupVaxh4Wkh24J8LdXc5ISrLcvqOqFpMucQXYDEmD1WhSAz11PP8AZKbozymM6+r3toKlNw5CQeoWfsF5a2ozQOB9Qtk4MPb6/hWfZ0t0PPMo3vLTP5xWi1DBVKWYVnAuMAYqGNIMFbuJqf05UIm8eYXklaYdNogIVQYozPC1CqZo9C15kotvhVngOEHBRbjEJkHemCExQP0St/4h3XSezeyS6q11QQG8RaRn/aHcpOnQogU9q6ZFvTZq1lP1DRP1XCvcvpPtXBmTzPXRfP722GYw6YlaQyrgNUjXpQcF556oZKFyJpVC0yDBTtW5c5rcdTPecEgiMrOGRUWbaY5aNUa5aSdY/D6lNUwNwE4n5eZ1WV7wzJU1K7jmcBkNFNw20nJo7UviPD5d+a0LDaDavC8AO06/ysKiATBTL7B2bc0/xNIvJbXRigAj27BKUr8OLSXNwmRiP3HVeoXUrKyrlla1SpEAKfd7yDQxIXQWVoDBhJTKsbZrXbrxgRkcp6LL2rSHvW0qDjugceOBcTgOwR/aDaTw51OjgBgXYSTqG8gOf4UtkUy0t13sz1wSuXTWbFftBlM7lSQcDkSMR0QHbZpjwhx8oHqVsX1m127vNBMJP+hpsMhjQecKse45srjLdptalR/E/hboBy/fqjHkMkR7hhPJDJGMJ44au2fJy3Ka8M7PbNUDoqbQpxVPl9EbZ4/U8kC/dNU+X0VsvFt5QqwpSBFvhCE7NFHhCCn6PFqgxWhsjZj6p3hgwZuP0HMo2ydimud50imDici4/wBoP1K6oUhAaAA0CA1uDQrhaZ9Cwpsd+mwOeMi7GDzJ07BalpQFNsDE5ucdTqSrUaQGQQdpkgdBDj2Ek/b5pw3P38PJe8AmeEaNby7k4k9uSwdpiRA/hb20PEY9Vzm1LgYgf5/hBOXumQSgJi5dJS6GseVmhVV2FBrimqPCZZijG0wlBM+ngQult6eAKwgBK37Y8IHRKlTdt4j2StaxEywx00/hNWolxUkYqajG2fB9nA4AhbdxtVlJhG8N6MACMJ1PJYTaYc0giQs12zWzw/MfcLLLG+OrDlxv09TptqDdZlm5xx+ZzKbt6MbpGQIA8s/zolrWg7didcgM0erV+EfnZYzjy22y5sZjuG6lYEz6eWCWuXgnBUqeEINNdMmnBctjVzl2VKOqtcjJVoZFUnTQ2eeM9krdn9U901YDjPYJKuf1D3SAm8pULyRkWOGA6K9lamrVZTbm5wE8hmT2Ak+SVqnLsuj9krfdp1bgjH/8qfc4vI8oHmVUgdCd0RTYOBggdTqT1zR6TJSlnTw5ytOixWawYs/alUDA6/fGPUBaN1WFNpcVx19tCXE8kFSm2K3Dhnr+y5O7qLWu7hzy5zjw6Dnz/OqxXjeKBGfUYhli0ajQEjVehcoUKFJUIUIypC0LW60WWpa6EBoXVHGR6ZenPyT2za280A5j6apO3rB7dx2fwlXs3kOx0/Mf59Uib9p4yvOz81SwPF5Kzs1FZmKRwKGzmr0cihahPRb0aD+EpVuaY+ApdmaWjttHq+EIdNsIlTwtQqeaC2LeaKLfIqb34VW3yKDNUbjcJnWEqHS6eZXrg4qlHRMmhuLyLC8g2I6mCAu8/ovdUaFADFrZd1c7E/Mlcv7O2nvbii0jAHed2ZxfYDzXZ3rpeT6JwKW7PzstG3YkrYJu4rblNzuQPqqNy3tXtbiLQcsAuac87nXMol7LnElDvBDQOaaWbcN3sMgkjUDQWjPn0Tt0YELNe2cdUHAaklBc1Mubqg7s4nAIOAQqlXc6cslRJcQvLy8g12pyhVJcDrqlKZTLWT3QTptnxMxmFLs0nse4xDT29f5hOOGKiov0aiMHIIGKPQycgDNIjXwFLMzTR8BS9JuqCFrN4QhUUe48AQKKALeaKLfIqbzRVoiAZQbStqY3XEhZzfF5rTtjwO81lsz80Bs7oXkL3wUJg97D0uKpU/tYGju4z/1WxcPxhL+y9IMtQdXuJPlhHlCqakvVT4bTtwqbbd+kRzKJbJXbj+EBMeONrtg+aVvs+yauHcSUvciShDKrmUBzExuqlSADKoyoxMeqWrHewGQRqp3WmNVAZAj17pKhR7UNMuagvahUoRXlJUJKWan7ZINKftigq06ND4h+dE5SrB2E4jPmk7R8GNCoq1t0h4yOBHUZpJs22qOTks3NM2zgWEjIhLMzUJOHwJZpxhMP8BS1E4plozc+BqXoao9z4Al6JzSMe60Q6RzVrs5KlvqmGlbHgekKQ4vNaNiJ3h0SlRkPjqkBZXkz7lq8mH//2Q==',
      caption: 'See you in a minute.',
      imageUrl: 'https://i.redd.it/nt6jl85jb3331.jpg',
      videoUrl: null,
      likes: 892,
      comments: 127,
    ),
    FeedPostPlaceholder(
      id: '2',
      username: 'tony_stark_contrast',
      avatarUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ9PKw4Rkv7j5tzyKrwwmcPCPKDxEs8LhNh2A&s',
      caption: 'I am.. Iron Man. Also, I am very busy. Please leave a message after the beep 🤖',
      imageUrl: 'https://i.redd.it/fyr7xwaowyv21.jpg',
      videoUrl: null,
      likes: 4200,
      comments: 333,
    ),
    FeedPostPlaceholder(
      id: '3',
      username: 'thor_raggin_on',
      avatarUrl: 'https://image-cdn-ak.spotifycdn.com/image/ab67706c0000da84dbd90ade4ca253d77c2b85ce',
      caption: 'Bring me Thanos! But first, let me clear this bridge real quick ⚡',
      imageUrl: null,
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',  
      likes: 9999,
      comments: 666,
    ),
    FeedPostPlaceholder(
      id: '4',
      username: 'cap_americas_ass',
      avatarUrl: 'https://wallpapers.com/images/featured/captain-america-pictures-pgk1eaynin4hhg1o.jpg',
      caption: 'That *is* America\'s ass. I don\'t make the rules 🇺🇸',
      imageUrl: 'https://static0.srcdn.com/wordpress/wp-content/uploads/2020/01/Chris-Evans-As-Captain-America-in-Avengers-Endgame.jpg?w=1600&h=900&fit=crop',
      videoUrl: null,
      likes: 1776,
      comments: 242,
    ),
    FeedPostPlaceholder(
      id: '5',
      username: 'loki_lowkey',
      avatarUrl: 'https://s.yimg.com/os/en/comingsoon_net_477/fbcf2d4eb576d1a71d2753df65376448',
      caption: 'I am burdened with glorious purpose. And burdened with being lowkey iconic ✨',
      imageUrl: 'https://static0.srcdn.com/wordpress/wp-content/uploads/2023/11/loki-protecting-the-multiverse-at-the-end-of-loki-season-2-episode-6.png?q=50&fit=contain&w=1400&h=700&dpr=1.5',
      videoUrl: null,
      likes: 2011,
      comments: 432,
    ),
  ];

  // The story circles at the top
  static const List<StoryPlaceholder> stories = [
    StoryPlaceholder(username: 'romanoffthebw', imageUrl: 'https://picsum.photos/seed/s1/200/200'),
    StoryPlaceholder(username: 'tony_stark_contrast', imageUrl: 'https://picsum.photos/seed/s2/200/200'),
    StoryPlaceholder(username: 'thor_raggin_on', imageUrl: 'https://picsum.photos/seed/s3/200/200'),
    StoryPlaceholder(username: 'cap_americas_ass', imageUrl: 'https://picsum.photos/seed/s4/200/200'),
    StoryPlaceholder(username: 'loki_lowkey', imageUrl: 'https://picsum.photos/seed/s5/200/200'),
  ];

  // Backup URLs (used when you need a default image or video)
  static const String defaultVideoUrl =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
  static const String defaultImageUrl = 'https://picsum.photos/800/800';

  // Profile info for each account (name, bio, profile pic, etc.)
  static const List<ProfilePlaceholder> profiles = [
    ProfilePlaceholder(
      username: 'romanoffthebw',
      fullName: 'Natasha Romanoff',
      bio: 'Red Room grad. Avenger. Assassin. Spy. She/her. Widow\'s out.',
      avatarUrl: 'https://picsum.photos/seed/bw/200/200',
      postsCount: 42,
      followers: 12000,
      following: 89,
      gridUrls: ['https://picsum.photos/seed/bw1/400/400', 'https://picsum.photos/seed/bw2/400/400', 'https://picsum.photos/seed/bw3/400/400', 'https://picsum.photos/seed/bw4/400/400', 'https://picsum.photos/seed/bw5/400/400', 'https://picsum.photos/seed/bw6/400/400'],
    ),
    ProfilePlaceholder(
      username: 'tony_stark_contrast',
      fullName: 'Tony Stark',
      bio: 'Genius, billionaire, playboy, philanthropist. Iron Man. I love you 3000.',
      avatarUrl: 'https://picsum.photos/seed/ironman/200/200',
      postsCount: 156,
      followers: 5000000,
      following: 12,
      gridUrls: ['https://picsum.photos/seed/im1/400/400', 'https://picsum.photos/seed/im2/400/400', 'https://picsum.photos/seed/im3/400/400', 'https://picsum.photos/seed/im4/400/400', 'https://picsum.photos/seed/im5/400/400', 'https://picsum.photos/seed/im6/400/400'],
    ),
    ProfilePlaceholder(
      username: 'thor_raggin_on',
      fullName: 'Thor Odinson',
      bio: 'God of Thunder. Asgard. Bring me Thanos! ⚡',
      avatarUrl: 'https://picsum.photos/seed/s3/200/200',
      postsCount: 88,
      followers: 999999,
      following: 8,
      gridUrls: ['https://picsum.photos/seed/th1/400/400', 'https://picsum.photos/seed/th2/400/400', 'https://picsum.photos/seed/th3/400/400', 'https://picsum.photos/seed/th4/400/400', 'https://picsum.photos/seed/th5/400/400', 'https://picsum.photos/seed/th6/400/400'],
    ),
    ProfilePlaceholder(
      username: 'cap_americas_ass',
      fullName: 'Steve Rogers',
      bio: 'Captain America. I can do this all day. 🇺🇸',
      avatarUrl: 'https://picsum.photos/seed/cap/200/200',
      postsCount: 34,
      followers: 2100000,
      following: 45,
      gridUrls: ['https://picsum.photos/seed/cap1/400/400', 'https://picsum.photos/seed/cap2/400/400', 'https://picsum.photos/seed/cap3/400/400', 'https://picsum.photos/seed/cap4/400/400', 'https://picsum.photos/seed/cap5/400/400', 'https://picsum.photos/seed/cap6/400/400'],
    ),
    ProfilePlaceholder(
      username: 'loki_lowkey',
      fullName: 'Loki Laufeyson',
      bio: 'God of Mischief. Burdened with glorious purpose. Lowkey iconic.',
      avatarUrl: 'https://picsum.photos/seed/loki/200/200',
      postsCount: 666,
      followers: 1111111,
      following: 1,
      gridUrls: ['https://picsum.photos/seed/loki1/400/400', 'https://picsum.photos/seed/loki2/400/400', 'https://picsum.photos/seed/loki3/400/400', 'https://picsum.photos/seed/loki4/400/400', 'https://picsum.photos/seed/loki5/400/400', 'https://picsum.photos/seed/loki6/400/400'],
    ),
  ];
}

// One person's profile: name, bio, profile pic, and their post grid
class ProfilePlaceholder {
  final String username;
  final String fullName;
  final String bio;
  final String avatarUrl;
  final int postsCount;
  final int followers;
  final int following;
  final List<String> gridUrls;

  const ProfilePlaceholder({
    required this.username,
    required this.fullName,
    required this.bio,
    required this.avatarUrl,
    required this.postsCount,
    required this.followers,
    required this.following,
    required this.gridUrls,
  });
}

// One post in the feed: who posted it, what they said, the image or video
class FeedPostPlaceholder {
  final String id;
  final String username;
  final String avatarUrl;
  final String caption;
  final String? imageUrl;
  final String? videoUrl;
  final int likes;
  final int comments;

  const FeedPostPlaceholder({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.caption,
    this.imageUrl,
    this.videoUrl,
    required this.likes,
    required this.comments,
  });
}

// One story circle: username and the picture to show
class StoryPlaceholder {
  final String username;
  final String? imageUrl;

  const StoryPlaceholder({required this.username, this.imageUrl});
}
